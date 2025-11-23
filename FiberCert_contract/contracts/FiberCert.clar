;; title: FiberCert
;; version: 1.0.0
;; summary: A supply chain protocol for tokenizing cotton batches with fair trade and sustainability proofs
;; description: FiberCert enables transparent tracking of cotton batches from farm to factory,
;;              with on-chain verification of fair trade practices and sustainability metrics

;; traits
;;

;; token definitions
;; Non-fungible token representing a cotton batch certificate
(define-non-fungible-token cotton-batch uint)

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-data (err u104))
(define-constant err-not-verified (err u105))
(define-constant err-batch-locked (err u106))

;; data vars
;;
(define-data-var batch-counter uint u0)

;; data maps
;;
;; Store cotton batch details
(define-map cotton-batches
  { batch-id: uint }
  {
    origin-farm: (string-ascii 100),
    farmer: principal,
    weight-kg: uint,
    harvest-date: uint,
    fair-trade-certified: bool,
    organic-certified: bool,
    carbon-footprint: uint,
    verification-timestamp: uint,
    verified-by: (optional principal),
    current-location: (string-ascii 100),
    is-locked: bool
  }
)

;; Track batch ownership transfers
(define-map batch-transfers
  { batch-id: uint, transfer-index: uint }
  {
    from: principal,
    to: principal,
    timestamp: uint,
    location: (string-ascii 100)
  }
)

;; Transfer count per batch
(define-map transfer-counts
  { batch-id: uint }
  { count: uint }
)

;; Authorized verifiers (data oracles)
(define-map authorized-verifiers
  { verifier: principal }
  {
    name: (string-ascii 50),
    active: bool
  }
)

;; Sustainability metrics per batch
(define-map sustainability-data
  { batch-id: uint }
  {
    water-usage-liters: uint,
    pesticide-free: bool,
    renewable-energy-pct: uint,
    fair-wage-paid: uint,
    worker-safety-score: uint
  }
)

;; public functions
;;

;; Register a new cotton batch
(define-public (register-batch
    (origin-farm (string-ascii 100))
    (weight-kg uint)
    (harvest-date uint)
    (fair-trade-certified bool)
    (organic-certified bool)
    (carbon-footprint uint)
    (current-location (string-ascii 100)))
  (let
    (
      (new-batch-id (+ (var-get batch-counter) u1))
    )
    ;; Validate input
    (asserts! (> weight-kg u0) err-invalid-data)
    (asserts! (> harvest-date u0) err-invalid-data)

    ;; Create batch record
    (map-set cotton-batches
      { batch-id: new-batch-id }
      {
        origin-farm: origin-farm,
        farmer: tx-sender,
        weight-kg: weight-kg,
        harvest-date: harvest-date,
        fair-trade-certified: fair-trade-certified,
        organic-certified: organic-certified,
        carbon-footprint: carbon-footprint,
        verification-timestamp: u0,
        verified-by: none,
        current-location: current-location,
        is-locked: false
      }
    )

    ;; Mint NFT to farmer
    (try! (nft-mint? cotton-batch new-batch-id tx-sender))

    ;; Initialize transfer count
    (map-set transfer-counts
      { batch-id: new-batch-id }
      { count: u0 }
    )

    ;; Update counter
    (var-set batch-counter new-batch-id)

    (ok new-batch-id)
  )
)

;; Add sustainability data to a batch (only batch owner)
(define-public (add-sustainability-data
    (batch-id uint)
    (water-usage-liters uint)
    (pesticide-free bool)
    (renewable-energy-pct uint)
    (fair-wage-paid uint)
    (worker-safety-score uint))
  (let
    (
      (batch-owner (unwrap! (nft-get-owner? cotton-batch batch-id) err-not-found))
    )
    ;; Only batch owner can add sustainability data
    (asserts! (is-eq tx-sender batch-owner) err-unauthorized)

    ;; Validate data
    (asserts! (<= renewable-energy-pct u100) err-invalid-data)
    (asserts! (<= worker-safety-score u100) err-invalid-data)

    ;; Store sustainability data
    (map-set sustainability-data
      { batch-id: batch-id }
      {
        water-usage-liters: water-usage-liters,
        pesticide-free: pesticide-free,
        renewable-energy-pct: renewable-energy-pct,
        fair-wage-paid: fair-wage-paid,
        worker-safety-score: worker-safety-score
      }
    )

    (ok true)
  )
)

;; Verify a batch (only authorized verifiers)
(define-public (verify-batch (batch-id uint))
  (let
    (
      (batch (unwrap! (map-get? cotton-batches { batch-id: batch-id }) err-not-found))
      (verifier-data (unwrap! (map-get? authorized-verifiers { verifier: tx-sender }) err-unauthorized))
    )
    ;; Check verifier is active
    (asserts! (get active verifier-data) err-unauthorized)

    ;; Update batch with verification
    (map-set cotton-batches
      { batch-id: batch-id }
      (merge batch {
        verification-timestamp: stacks-block-height,
        verified-by: (some tx-sender)
      })
    )

    (ok true)
  )
)

;; Transfer batch ownership
(define-public (transfer-batch
    (batch-id uint)
    (recipient principal)
    (new-location (string-ascii 100)))
  (let
    (
      (batch (unwrap! (map-get? cotton-batches { batch-id: batch-id }) err-not-found))
      (transfer-count-data (unwrap! (map-get? transfer-counts { batch-id: batch-id }) err-not-found))
      (current-count (get count transfer-count-data))
      (new-count (+ current-count u1))
    )
    ;; Check if batch is locked
    (asserts! (not (get is-locked batch)) err-batch-locked)

    ;; Transfer NFT
    (try! (nft-transfer? cotton-batch batch-id tx-sender recipient))

    ;; Record transfer
    (map-set batch-transfers
      { batch-id: batch-id, transfer-index: new-count }
      {
        from: tx-sender,
        to: recipient,
        timestamp: stacks-block-height,
        location: new-location
      }
    )

    ;; Update transfer count
    (map-set transfer-counts
      { batch-id: batch-id }
      { count: new-count }
    )

    ;; Update location
    (map-set cotton-batches
      { batch-id: batch-id }
      (merge batch { current-location: new-location })
    )

    (ok true)
  )
)

;; Lock a batch (prevents further transfers - useful for final processing)
(define-public (lock-batch (batch-id uint))
  (let
    (
      (batch (unwrap! (map-get? cotton-batches { batch-id: batch-id }) err-not-found))
      (batch-owner (unwrap! (nft-get-owner? cotton-batch batch-id) err-not-found))
    )
    ;; Only owner can lock
    (asserts! (is-eq tx-sender batch-owner) err-unauthorized)

    ;; Lock the batch
    (map-set cotton-batches
      { batch-id: batch-id }
      (merge batch { is-locked: true })
    )

    (ok true)
  )
)

;; Add authorized verifier (only contract owner)
(define-public (add-verifier
    (verifier principal)
    (name (string-ascii 50)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)

    (map-set authorized-verifiers
      { verifier: verifier }
      {
        name: name,
        active: true
      }
    )

    (ok true)
  )
)

;; Deactivate verifier (only contract owner)
(define-public (deactivate-verifier (verifier principal))
  (let
    (
      (verifier-data (unwrap! (map-get? authorized-verifiers { verifier: verifier }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)

    (map-set authorized-verifiers
      { verifier: verifier }
      (merge verifier-data { active: false })
    )

    (ok true)
  )
)

;; read only functions
;;

;; Get batch details
(define-read-only (get-batch-info (batch-id uint))
  (map-get? cotton-batches { batch-id: batch-id })
)

;; Get batch owner
(define-read-only (get-batch-owner (batch-id uint))
  (ok (nft-get-owner? cotton-batch batch-id))
)

;; Get sustainability data
(define-read-only (get-sustainability-info (batch-id uint))
  (map-get? sustainability-data { batch-id: batch-id })
)

;; Get transfer history
(define-read-only (get-transfer (batch-id uint) (transfer-index uint))
  (map-get? batch-transfers { batch-id: batch-id, transfer-index: transfer-index })
)

;; Get total transfers for a batch
(define-read-only (get-transfer-count (batch-id uint))
  (map-get? transfer-counts { batch-id: batch-id })
)

;; Check if batch is verified
(define-read-only (is-batch-verified (batch-id uint))
  (match (map-get? cotton-batches { batch-id: batch-id })
    batch (ok (is-some (get verified-by batch)))
    (err err-not-found)
  )
)

;; Check if verifier is authorized
(define-read-only (is-authorized-verifier (verifier principal))
  (match (map-get? authorized-verifiers { verifier: verifier })
    verifier-data (ok (get active verifier-data))
    (ok false)
  )
)

;; Get current batch counter
(define-read-only (get-batch-counter)
  (ok (var-get batch-counter))
)

;; Check if batch meets sustainability criteria
(define-read-only (check-sustainability-compliance (batch-id uint))
  (let
    (
      (batch (unwrap! (map-get? cotton-batches { batch-id: batch-id }) err-not-found))
      (sustainability (map-get? sustainability-data { batch-id: batch-id }))
    )
    (ok {
      fair-trade: (get fair-trade-certified batch),
      organic: (get organic-certified batch),
      verified: (is-some (get verified-by batch)),
      has-sustainability-data: (is-some sustainability)
    })
  )
)

;; private functions
;;
