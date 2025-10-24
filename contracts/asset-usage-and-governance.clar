;; Asset Usage and Governance Contract
;; Manages fair scheduling of asset usage, maintenance tracking, and democratic voting

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-unauthorized (err u202))
(define-constant err-invalid-amount (err u203))
(define-constant err-slot-taken (err u204))
(define-constant err-invalid-slot (err u205))
(define-constant err-voting-closed (err u206))
(define-constant err-already-voted (err u207))
(define-constant err-proposal-active (err u208))
(define-constant err-insufficient-votes (err u209))
(define-constant err-not-member (err u210))

;; Data Variables
(define-data-var usage-fee-per-hour uint u10000)
(define-data-var maintenance-fund uint u0)
(define-data-var proposal-nonce uint u0)
(define-data-var booking-nonce uint u0)
(define-data-var min-voting-power uint u1)
(define-data-var proposal-duration uint u1440) ;; blocks (~10 days)

;; Data Maps
(define-map usage-bookings
  uint
  {
    member: principal,
    start-time: uint,
    end-time: uint,
    duration-hours: uint,
    fee-paid: uint,
    completed: bool,
    asset-id: uint
  }
)

(define-map maintenance-records
  uint
  {
    asset-id: uint,
    reported-by: principal,
    issue-description: (string-ascii 256),
    cost: uint,
    timestamp: uint,
    resolved: bool
  }
)

(define-map member-usage-stats
  principal
  {
    total-bookings: uint,
    total-hours: uint,
    total-fees-paid: uint,
    damage-incidents: uint
  }
)

(define-map proposals
  uint
  {
    proposer: principal,
    title: (string-ascii 128),
    description: (string-ascii 512),
    proposal-type: (string-ascii 32),
    amount: uint,
    votes-for: uint,
    votes-against: uint,
    start-block: uint,
    end-block: uint,
    executed: bool,
    active: bool
  }
)

(define-map votes
  {proposal-id: uint, voter: principal}
  {
    vote: bool,
    voting-power: uint,
    timestamp: uint
  }
)

(define-map member-voting-power
  principal
  uint
)

(define-data-var maintenance-nonce uint u0)

;; Read-only functions
(define-read-only (get-booking (booking-id uint))
  (ok (map-get? usage-bookings booking-id))
)

(define-read-only (get-usage-stats (member principal))
  (ok (map-get? member-usage-stats member))
)

(define-read-only (get-maintenance-record (record-id uint))
  (ok (map-get? maintenance-records record-id))
)

(define-read-only (get-maintenance-fund)
  (ok (var-get maintenance-fund))
)

(define-read-only (get-proposal (proposal-id uint))
  (ok (map-get? proposals proposal-id))
)

(define-read-only (get-vote (proposal-id uint) (voter principal))
  (ok (map-get? votes {proposal-id: proposal-id, voter: voter}))
)

(define-read-only (get-usage-fee)
  (ok (var-get usage-fee-per-hour))
)

(define-read-only (get-member-voting-power (member principal))
  (ok (default-to u0 (map-get? member-voting-power member)))
)

;; Public functions
(define-public (register-voting-power (member principal) (power uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set member-voting-power member power)
    (ok true)
  )
)

(define-public (book-usage (asset-id uint) (start-time uint) (duration-hours uint))
  (let
    (
      (member tx-sender)
      (booking-id (var-get booking-nonce))
      (fee (* duration-hours (var-get usage-fee-per-hour)))
      (end-time (+ start-time (* duration-hours u3600)))
      (voting-power (default-to u0 (map-get? member-voting-power member)))
    )
    (asserts! (> duration-hours u0) err-invalid-amount)
    (asserts! (>= voting-power (var-get min-voting-power)) err-not-member)
    
    (map-set usage-bookings booking-id {
      member: member,
      start-time: start-time,
      end-time: end-time,
      duration-hours: duration-hours,
      fee-paid: fee,
      completed: false,
      asset-id: asset-id
    })
    
    ;; Update member stats
    (match (map-get? member-usage-stats member)
      stats
        (map-set member-usage-stats member {
          total-bookings: (+ (get total-bookings stats) u1),
          total-hours: (+ (get total-hours stats) duration-hours),
          total-fees-paid: (+ (get total-fees-paid stats) fee),
          damage-incidents: (get damage-incidents stats)
        })
      (map-set member-usage-stats member {
        total-bookings: u1,
        total-hours: duration-hours,
        total-fees-paid: fee,
        damage-incidents: u0
      })
    )
    
    (var-set booking-nonce (+ booking-id u1))
    (var-set maintenance-fund (+ (var-get maintenance-fund) fee))
    (ok booking-id)
  )
)

(define-public (complete-booking (booking-id uint))
  (let
    (
      (booking (unwrap! (map-get? usage-bookings booking-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get member booking)) err-unauthorized)
    (asserts! (not (get completed booking)) err-invalid-amount)
    
    (map-set usage-bookings booking-id (merge booking {completed: true}))
    (ok true)
  )
)

(define-public (report-maintenance (asset-id uint) (description (string-ascii 256)) (cost uint))
  (let
    (
      (reporter tx-sender)
      (record-id (var-get maintenance-nonce))
      (voting-power (default-to u0 (map-get? member-voting-power reporter)))
    )
    (asserts! (>= voting-power (var-get min-voting-power)) err-not-member)
    
    (map-set maintenance-records record-id {
      asset-id: asset-id,
      reported-by: reporter,
      issue-description: description,
      cost: cost,
      timestamp: stacks-block-height,
      resolved: false
    })
    
    (var-set maintenance-nonce (+ record-id u1))
    (ok record-id)
  )
)

(define-public (resolve-maintenance (record-id uint))
  (let
    (
      (record (unwrap! (map-get? maintenance-records record-id) err-not-found))
      (cost (get cost record))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= cost (var-get maintenance-fund)) err-insufficient-votes)
    
    (map-set maintenance-records record-id (merge record {resolved: true}))
    (var-set maintenance-fund (- (var-get maintenance-fund) cost))
    (ok true)
  )
)

(define-public (create-proposal (title (string-ascii 128)) (description (string-ascii 512)) 
                                 (proposal-type (string-ascii 32)) (amount uint))
  (let
    (
      (proposer tx-sender)
      (proposal-id (var-get proposal-nonce))
      (voting-power (default-to u0 (map-get? member-voting-power proposer)))
    )
    (asserts! (>= voting-power (var-get min-voting-power)) err-not-member)
    
    (map-set proposals proposal-id {
      proposer: proposer,
      title: title,
      description: description,
      proposal-type: proposal-type,
      amount: amount,
      votes-for: u0,
      votes-against: u0,
      start-block: stacks-block-height,
      end-block: (+ stacks-block-height (var-get proposal-duration)),
      executed: false,
      active: true
    })
    
    (var-set proposal-nonce (+ proposal-id u1))
    (ok proposal-id)
  )
)

(define-public (vote-on-proposal (proposal-id uint) (vote-for bool))
  (let
    (
      (voter tx-sender)
      (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
      (voting-power (default-to u0 (map-get? member-voting-power voter)))
    )
    (asserts! (get active proposal) err-voting-closed)
    (asserts! (<= stacks-block-height (get end-block proposal)) err-voting-closed)
    (asserts! (>= voting-power (var-get min-voting-power)) err-not-member)
    (asserts! (is-none (map-get? votes {proposal-id: proposal-id, voter: voter})) err-already-voted)
    
    (map-set votes {proposal-id: proposal-id, voter: voter} {
      vote: vote-for,
      voting-power: voting-power,
      timestamp: stacks-block-height
    })
    
    (if vote-for
      (map-set proposals proposal-id (merge proposal {
        votes-for: (+ (get votes-for proposal) voting-power)
      }))
      (map-set proposals proposal-id (merge proposal {
        votes-against: (+ (get votes-against proposal) voting-power)
      }))
    )
    
    (ok true)
  )
)

(define-public (execute-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (get active proposal) err-proposal-active)
    (asserts! (> stacks-block-height (get end-block proposal)) err-proposal-active)
    (asserts! (not (get executed proposal)) err-proposal-active)
    (asserts! (> (get votes-for proposal) (get votes-against proposal)) err-insufficient-votes)
    
    (map-set proposals proposal-id (merge proposal {
      executed: true,
      active: false
    }))
    
    (ok true)
  )
)

(define-public (update-usage-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> new-fee u0) err-invalid-amount)
    (var-set usage-fee-per-hour new-fee)
    (ok true)
  )
)

(define-public (record-damage-incident (member principal))
  (let
    (
      (stats (unwrap! (map-get? member-usage-stats member) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set member-usage-stats member (merge stats {
      damage-incidents: (+ (get damage-incidents stats) u1)
    }))
    (ok true)
  )
)

;; title: asset-usage-and-governance
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

