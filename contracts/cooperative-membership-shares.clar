;; Cooperative Membership Shares Contract
;; Manages transferable membership shares with voting rights proportional to investment

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-member (err u103))
(define-constant err-insufficient-shares (err u104))
(define-constant err-invalid-amount (err u105))
(define-constant err-pending-approval (err u106))
(define-constant err-not-pending (err u107))
(define-constant err-self-transfer (err u108))

;; Data Variables
(define-data-var total-shares uint u0)
(define-data-var share-price uint u1000000) ;; Price in microSTX
(define-data-var min-shares uint u1)
(define-data-var max-shares-per-member uint u100)
(define-data-var cooperative-treasury uint u0)

;; Data Maps
(define-map members
  principal
  {
    shares: uint,
    joined-at: uint,
    voting-power: uint,
    is-active: bool,
    total-investment: uint
  }
)

(define-map pending-members
  principal
  {
    requested-shares: uint,
    requested-at: uint,
    investment-amount: uint
  }
)

(define-map member-exits
  principal
  {
    shares-to-exit: uint,
    exit-value: uint,
    requested-at: uint,
    approved: bool
  }
)

(define-map share-transfers
  uint
  {
    from: principal,
    to: principal,
    shares: uint,
    timestamp: uint,
    completed: bool
  }
)

(define-data-var transfer-nonce uint u0)

;; Read-only functions
(define-read-only (get-member-info (member principal))
  (ok (map-get? members member))
)

(define-read-only (get-member-shares (member principal))
  (ok (get shares (default-to 
    {shares: u0, joined-at: u0, voting-power: u0, is-active: false, total-investment: u0}
    (map-get? members member)
  )))
)

(define-read-only (get-voting-power (member principal))
  (ok (get voting-power (default-to 
    {shares: u0, joined-at: u0, voting-power: u0, is-active: false, total-investment: u0}
    (map-get? members member)
  )))
)

(define-read-only (get-total-shares)
  (ok (var-get total-shares))
)

(define-read-only (get-share-price)
  (ok (var-get share-price))
)

(define-read-only (get-cooperative-treasury)
  (ok (var-get cooperative-treasury))
)

(define-read-only (is-member (account principal))
  (ok (default-to false (get is-active (map-get? members account))))
)

(define-read-only (get-pending-application (applicant principal))
  (ok (map-get? pending-members applicant))
)

(define-read-only (get-exit-request (member principal))
  (ok (map-get? member-exits member))
)

;; Public functions
(define-public (request-membership (requested-shares uint))
  (let
    (
      (applicant tx-sender)
      (investment (* requested-shares (var-get share-price)))
    )
    (asserts! (> requested-shares u0) err-invalid-amount)
    (asserts! (>= requested-shares (var-get min-shares)) err-invalid-amount)
    (asserts! (is-none (map-get? members applicant)) err-already-member)
    (asserts! (is-none (map-get? pending-members applicant)) err-pending-approval)
    
    (map-set pending-members applicant {
      requested-shares: requested-shares,
      requested-at: stacks-block-height,
      investment-amount: investment
    })
    (ok true)
  )
)

(define-public (approve-membership (applicant principal))
  (let
    (
      (pending (unwrap! (map-get? pending-members applicant) err-not-pending))
      (shares (get requested-shares pending))
      (investment (get investment-amount pending))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set members applicant {
      shares: shares,
      joined-at: stacks-block-height,
      voting-power: shares,
      is-active: true,
      total-investment: investment
    })
    
    (var-set total-shares (+ (var-get total-shares) shares))
    (var-set cooperative-treasury (+ (var-get cooperative-treasury) investment))
    (map-delete pending-members applicant)
    (ok true)
  )
)

(define-public (reject-membership (applicant principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-some (map-get? pending-members applicant)) err-not-pending)
    (map-delete pending-members applicant)
    (ok true)
  )
)

(define-public (transfer-shares (recipient principal) (share-amount uint))
  (let
    (
      (sender tx-sender)
      (sender-data (unwrap! (map-get? members sender) err-not-found))
      (sender-shares (get shares sender-data))
      (nonce (var-get transfer-nonce))
    )
    (asserts! (not (is-eq sender recipient)) err-self-transfer)
    (asserts! (> share-amount u0) err-invalid-amount)
    (asserts! (>= sender-shares share-amount) err-insufficient-shares)
    (asserts! (get is-active sender-data) err-unauthorized)
    
    ;; Update sender
    (map-set members sender (merge sender-data {
      shares: (- sender-shares share-amount),
      voting-power: (- sender-shares share-amount)
    }))
    
    ;; Update or create recipient
    (match (map-get? members recipient)
      recipient-data
        (map-set members recipient (merge recipient-data {
          shares: (+ (get shares recipient-data) share-amount),
          voting-power: (+ (get voting-power recipient-data) share-amount)
        }))
      (map-set members recipient {
        shares: share-amount,
        joined-at: stacks-block-height,
        voting-power: share-amount,
        is-active: true,
        total-investment: u0
      })
    )
    
    ;; Record transfer
    (map-set share-transfers nonce {
      from: sender,
      to: recipient,
      shares: share-amount,
      timestamp: stacks-block-height,
      completed: true
    })
    
    (var-set transfer-nonce (+ nonce u1))
    (ok true)
  )
)

(define-public (request-exit (share-amount uint))
  (let
    (
      (member tx-sender)
      (member-data (unwrap! (map-get? members member) err-not-found))
      (member-shares (get shares member-data))
      (exit-value (* share-amount (var-get share-price)))
    )
    (asserts! (> share-amount u0) err-invalid-amount)
    (asserts! (>= member-shares share-amount) err-insufficient-shares)
    (asserts! (get is-active member-data) err-unauthorized)
    
    (map-set member-exits member {
      shares-to-exit: share-amount,
      exit-value: exit-value,
      requested-at: stacks-block-height,
      approved: false
    })
    (ok true)
  )
)

(define-public (approve-exit (member principal))
  (let
    (
      (exit-data (unwrap! (map-get? member-exits member) err-not-found))
      (member-data (unwrap! (map-get? members member) err-not-found))
      (shares-to-exit (get shares-to-exit exit-data))
      (current-shares (get shares member-data))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (if (is-eq shares-to-exit current-shares)
      ;; Full exit - deactivate member
      (map-set members member (merge member-data {
        shares: u0,
        voting-power: u0,
        is-active: false
      }))
      ;; Partial exit - reduce shares
      (map-set members member (merge member-data {
        shares: (- current-shares shares-to-exit),
        voting-power: (- current-shares shares-to-exit)
      }))
    )
    
    (var-set total-shares (- (var-get total-shares) shares-to-exit))
    (map-delete member-exits member)
    (ok true)
  )
)

(define-public (update-share-price (new-price uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> new-price u0) err-invalid-amount)
    (var-set share-price new-price)
    (ok true)
  )
)

(define-public (set-share-limits (min uint) (max uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> min u0) err-invalid-amount)
    (asserts! (> max min) err-invalid-amount)
    (var-set min-shares min)
    (var-set max-shares-per-member max)
    (ok true)
  )
)

;; title: cooperative-membership-shares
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

