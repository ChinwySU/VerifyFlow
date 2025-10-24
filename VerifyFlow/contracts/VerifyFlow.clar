;; VerifyFlow - Product Verification and Tracking Smart Contract
;; A decentralized product authenticity tracker secured by Bitcoin through Stacks

;; Constants
(define-constant contract-admin tx-sender)
(define-constant err-admin-only (err u100))
(define-constant err-product-not-found (err u101))
(define-constant err-access-denied (err u102))
(define-constant err-product-exists (err u103))
(define-constant err-invalid-stage (err u104))

;; Data Variables
(define-data-var product-index uint u0)

;; Product Stage Options
(define-constant STAGE-MANUFACTURED u0)
(define-constant STAGE-QUALITY-CHECK u1)
(define-constant STAGE-DISPATCHED u2)
(define-constant STAGE-AUTHENTICATED u3)

;; Data Maps
(define-map product-registry
    { product-id: uint }
    {
        product-name: (string-ascii 100),
        manufacturer: principal,
        current-owner: principal,
        stage: uint,
        manufactured-at: uint,
        last-updated: uint,
        origin-facility: (string-ascii 100),
        target-facility: (string-ascii 100)
    }
)

(define-map verification-log
    { product-id: uint, log-id: uint }
    {
        verifier: principal,
        stage: uint,
        facility: (string-ascii 100),
        logged-at: uint,
        remarks: (string-ascii 256)
    }
)

(define-map log-tracker
    { product-id: uint }
    { total-logs: uint }
)

(define-map verified-entities
    { entity: principal, manufacturer: principal }
    { verified: bool }
)

;; Read-only functions
(define-read-only (get-product (product-id uint))
    (map-get? product-registry { product-id: product-id })
)

(define-read-only (get-verification (product-id uint) (log-id uint))
    (map-get? verification-log { product-id: product-id, log-id: log-id })
)

(define-read-only (get-log-count (product-id uint))
    (default-to { total-logs: u0 } (map-get? log-tracker { product-id: product-id }))
)

(define-read-only (is-entity-verified (entity principal) (manufacturer principal))
    (default-to false (get verified (map-get? verified-entities { entity: entity, manufacturer: manufacturer })))
)

;; Private functions
(define-private (increment-logs (product-id uint))
    (let
        (
            (existing-logs (get total-logs (get-log-count product-id)))
            (updated-logs (+ existing-logs u1))
        )
        (map-set log-tracker
            { product-id: product-id }
            { total-logs: updated-logs }
        )
        updated-logs
    )
)

;; Public functions
(define-public (register-product (product-name (string-ascii 100)) (origin-facility (string-ascii 100)) (target-facility (string-ascii 100)))
    (let
        (
            (product-id (var-get product-index))
            (current-block stacks-block-height)
        )
        ;; Create product record
        (map-set product-registry
            { product-id: product-id }
            {
                product-name: product-name,
                manufacturer: tx-sender,
                current-owner: tx-sender,
                stage: STAGE-MANUFACTURED,
                manufactured-at: current-block,
                last-updated: current-block,
                origin-facility: origin-facility,
                target-facility: target-facility
            }
        )
        ;; Initialize log tracker
        (map-set log-tracker
            { product-id: product-id }
            { total-logs: u0 }
        )
        ;; Record initial verification
        (map-set verification-log
            { product-id: product-id, log-id: u0 }
            {
                verifier: tx-sender,
                stage: STAGE-MANUFACTURED,
                facility: origin-facility,
                logged-at: current-block,
                remarks: "Product manufactured and registered"
            }
        )
        ;; Increment log count
        (increment-logs product-id)
        ;; Increment product index
        (var-set product-index (+ product-id u1))
        (ok product-id)
    )
)

(define-public (update-product-stage (product-id uint) (new-stage uint) (facility (string-ascii 100)) (remarks (string-ascii 256)))
    (let
        (
            (product-info (unwrap! (get-product product-id) err-product-not-found))
            (next-log (get total-logs (get-log-count product-id)))
            (current-block stacks-block-height)
        )
        ;; Check if caller is current owner or verified entity
        (asserts! (or 
            (is-eq tx-sender (get current-owner product-info))
            (is-entity-verified tx-sender (get manufacturer product-info))
        ) err-access-denied)
        
        ;; Validate stage
        (asserts! (<= new-stage STAGE-AUTHENTICATED) err-invalid-stage)
        
        ;; Update product
        (map-set product-registry
            { product-id: product-id }
            (merge product-info {
                stage: new-stage,
                last-updated: current-block
            })
        )
        
        ;; Add verification log
        (map-set verification-log
            { product-id: product-id, log-id: next-log }
            {
                verifier: tx-sender,
                stage: new-stage,
                facility: facility,
                logged-at: current-block,
                remarks: remarks
            }
        )
        
        ;; Increment log count
        (increment-logs product-id)
        (ok true)
    )
)

(define-public (transfer-ownership (product-id uint) (new-owner principal) (facility (string-ascii 100)) (remarks (string-ascii 256)))
    (let
        (
            (product-info (unwrap! (get-product product-id) err-product-not-found))
            (next-log (get total-logs (get-log-count product-id)))
            (current-block stacks-block-height)
        )
        ;; Check if caller is current owner or verified entity
        (asserts! (or 
            (is-eq tx-sender (get current-owner product-info))
            (is-entity-verified tx-sender (get manufacturer product-info))
        ) err-access-denied)
        
        ;; Update product owner
        (map-set product-registry
            { product-id: product-id }
            (merge product-info {
                current-owner: new-owner,
                last-updated: current-block,
                stage: STAGE-DISPATCHED
            })
        )
        
        ;; Add verification log
        (map-set verification-log
            { product-id: product-id, log-id: next-log }
            {
                verifier: new-owner,
                stage: STAGE-DISPATCHED,
                facility: facility,
                logged-at: current-block,
                remarks: remarks
            }
        )
        
        ;; Increment log count
        (increment-logs product-id)
        (ok true)
    )
)

(define-public (verify-entity (entity principal))
    (begin
        (map-set verified-entities
            { entity: entity, manufacturer: tx-sender }
            { verified: true }
        )
        (ok true)
    )
)

(define-public (revoke-entity (entity principal))
    (begin
        (map-set verified-entities
            { entity: entity, manufacturer: tx-sender }
            { verified: false }
        )
        (ok true)
    )
)