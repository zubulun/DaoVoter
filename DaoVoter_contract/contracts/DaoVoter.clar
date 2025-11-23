;; title: DaoVoter
;; version: 1.0.0
;; summary: Contribution token for DAO members
;; description: Mints contribution tokens to quantify on-chain participation and governance power

;; traits
;;

;; token definitions
(define-fungible-token dao-contribution-token)

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-AMOUNT (err u101))
(define-constant ERR-MEMBER-EXISTS (err u102))
(define-constant ERR-NOT-MEMBER (err u103))
(define-constant ERR-INSUFFICIENT-BALANCE (err u104))

;; data vars
(define-data-var total-members uint u0)
(define-data-var total-contributions uint u0)
(define-data-var minting-enabled bool true)

;; data maps
(define-map members
  principal
  {
    joined-at: uint,
    contribution-count: uint,
    is-active: bool
  }
)

(define-map admins principal bool)

;; Initialize contract owner as admin
(map-set admins CONTRACT-OWNER true)

;; public functions

;; Register a new DAO member
(define-public (register-member (member principal))
  (begin
    (asserts! (is-admin tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-none (map-get? members member)) ERR-MEMBER-EXISTS)
    (map-set members member {
      joined-at: stacks-block-height,
      contribution-count: u0,
      is-active: true
    })
    (var-set total-members (+ (var-get total-members) u1))
    (ok true)
  )
)

;; Mint contribution tokens to a member
(define-public (mint-contribution (recipient principal) (amount uint))
  (begin
    (asserts! (is-admin tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (var-get minting-enabled) ERR-NOT-AUTHORIZED)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (is-member recipient) ERR-NOT-MEMBER)
    (try! (ft-mint? dao-contribution-token amount recipient))
    (update-contribution-count recipient amount)
    (var-set total-contributions (+ (var-get total-contributions) amount))
    (ok true)
  )
)

;; Transfer contribution tokens between members
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    (asserts! (is-eq tx-sender sender) ERR-NOT-AUTHORIZED)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (is-member recipient) ERR-NOT-MEMBER)
    (try! (ft-transfer? dao-contribution-token amount sender recipient))
    (match memo to-print (print to-print) 0x)
    (ok true)
  )
)

;; Add a new admin
(define-public (add-admin (new-admin principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set admins new-admin true)
    (ok true)
  )
)

;; Remove an admin
(define-public (remove-admin (admin principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (not (is-eq admin CONTRACT-OWNER)) ERR-NOT-AUTHORIZED)
    (map-delete admins admin)
    (ok true)
  )
)

;; Deactivate a member
(define-public (deactivate-member (member principal))
  (let ((member-data (unwrap! (map-get? members member) ERR-NOT-MEMBER)))
    (asserts! (is-admin tx-sender) ERR-NOT-AUTHORIZED)
    (map-set members member (merge member-data { is-active: false }))
    (ok true)
  )
)

;; Reactivate a member
(define-public (reactivate-member (member principal))
  (let ((member-data (unwrap! (map-get? members member) ERR-NOT-MEMBER)))
    (asserts! (is-admin tx-sender) ERR-NOT-AUTHORIZED)
    (map-set members member (merge member-data { is-active: true }))
    (ok true)
  )
)

;; Toggle minting on/off
(define-public (set-minting-enabled (enabled bool))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (var-set minting-enabled enabled)
    (ok true)
  )
)

;; Burn tokens (only token holder can burn their own tokens)
(define-public (burn (amount uint))
  (begin
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (>= (ft-get-balance dao-contribution-token tx-sender) amount) ERR-INSUFFICIENT-BALANCE)
    (try! (ft-burn? dao-contribution-token amount tx-sender))
    (var-set total-contributions (- (var-get total-contributions) amount))
    (ok true)
  )
)

;; read only functions

;; Get the balance of contribution tokens for a principal
(define-read-only (get-balance (account principal))
  (ok (ft-get-balance dao-contribution-token account))
)

;; Get total supply of contribution tokens
(define-read-only (get-total-supply)
  (ok (ft-get-supply dao-contribution-token))
)

;; Get member information
(define-read-only (get-member-info (member principal))
  (map-get? members member)
)

;; Check if an address is a member
(define-read-only (is-member (account principal))
  (match (map-get? members account)
    member-data (get is-active member-data)
    false
  )
)

;; Check if an address is an admin
(define-read-only (is-admin (account principal))
  (default-to false (map-get? admins account))
)

;; Get total number of registered members
(define-read-only (get-total-members)
  (ok (var-get total-members))
)

;; Get total contributions minted
(define-read-only (get-total-contributions)
  (ok (var-get total-contributions))
)

;; Check if minting is enabled
(define-read-only (is-minting-enabled)
  (ok (var-get minting-enabled))
)

;; Get governance power (alias for balance - can be extended for weighted voting)
(define-read-only (get-governance-power (account principal))
  (ok (ft-get-balance dao-contribution-token account))
)

;; Get token name
(define-read-only (get-name)
  (ok "DAO Contribution Token")
)

;; Get token symbol
(define-read-only (get-symbol)
  (ok "DCT")
)

;; Get token decimals
(define-read-only (get-decimals)
  (ok u0)
)

;; Get token URI
(define-read-only (get-token-uri)
  (ok none)
)

;; private functions

;; Update the contribution count for a member
(define-private (update-contribution-count (member principal) (amount uint))
  (match (map-get? members member)
    member-data
      (map-set members member
        (merge member-data { contribution-count: (+ (get contribution-count member-data) amount) })
      )
    false
  )
)
