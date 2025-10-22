;; title-recorder.clar
;; Land Title Record System - Records land titles with ownership history tracking and fraud prevention

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_TITLE_NOT_FOUND (err u101))
(define-constant ERR_TITLE_EXISTS (err u102))
(define-constant ERR_INVALID_TRANSFER (err u103))
(define-constant ERR_INVALID_INPUT (err u104))
(define-constant ERR_RECORDER_NOT_AUTHORIZED (err u105))

;; Data Variables
(define-data-var title-counter uint u0)
(define-data-var transfer-counter uint u0)

;; Data Maps
(define-map land-titles
  { title-id: uint }
  {
    property-address: (string-ascii 200),
    legal-description: (string-ascii 500),
    parcel-id: (string-ascii 100),
    current-owner: principal,
    previous-owner: (optional principal),
    recorded-date: uint,
    last-transfer-date: uint,
    property-size-sqft: uint,
    property-value: uint,
    is-active: bool,
    fraud-flags: uint
  }
)

(define-map ownership-history
  { title-id: uint, transfer-id: uint }
  {
    from-owner: principal,
    to-owner: principal,
    transfer-date: uint,
    transfer-price: uint,
    transfer-type: (string-ascii 50),
    document-hash: (buff 32),
    recorder: principal
  }
)

(define-map owner-titles
  { owner: principal, title-id: uint }
  { is-current: bool }
)

(define-map authorized-recorders
  { recorder: principal }
  { is-authorized: bool, recorder-name: (string-ascii 100) }
)

(define-map title-liens
  { title-id: uint, lien-id: uint }
  {
    lienholder: principal,
    lien-amount: uint,
    lien-type: (string-ascii 50),
    filed-date: uint,
    is-released: bool
  }
)

;; Private Functions
(define-private (is-authorized-recorder (recorder principal))
  (default-to false 
    (get is-authorized (map-get? authorized-recorders { recorder: recorder }))
  )
)

;; Public Functions

;; Add authorized recorder (admin only)
(define-public (add-authorized-recorder (recorder principal) (recorder-name (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (ok (map-set authorized-recorders
      { recorder: recorder }
      { is-authorized: true, recorder-name: recorder-name }
    ))
  )
)

;; Remove authorized recorder (admin only)
(define-public (remove-authorized-recorder (recorder principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (ok (map-set authorized-recorders
      { recorder: recorder }
      { is-authorized: false, recorder-name: "" }
    ))
  )
)

;; Record new land title
(define-public (record-title
    (property-address (string-ascii 200))
    (legal-description (string-ascii 500))
    (parcel-id (string-ascii 100))
    (owner principal)
    (property-size-sqft uint)
    (property-value uint)
  )
  (let
    (
      (new-title-id (+ (var-get title-counter) u1))
    )
    (asserts! (is-authorized-recorder tx-sender) ERR_RECORDER_NOT_AUTHORIZED)
    (asserts! (> property-size-sqft u0) ERR_INVALID_INPUT)
    
    (map-set land-titles
      { title-id: new-title-id }
      {
        property-address: property-address,
        legal-description: legal-description,
        parcel-id: parcel-id,
        current-owner: owner,
        previous-owner: none,
        recorded-date: stacks-block-height,
        last-transfer-date: stacks-block-height,
        property-size-sqft: property-size-sqft,
        property-value: property-value,
        is-active: true,
        fraud-flags: u0
      }
    )
    
    (map-set owner-titles
      { owner: owner, title-id: new-title-id }
      { is-current: true }
    )
    
    (var-set title-counter new-title-id)
    (ok new-title-id)
  )
)

;; Transfer title ownership
(define-public (transfer-title
    (title-id uint)
    (new-owner principal)
    (transfer-price uint)
    (transfer-type (string-ascii 50))
    (document-hash (buff 32))
  )
  (let
    (
      (title (unwrap! (map-get? land-titles { title-id: title-id }) ERR_TITLE_NOT_FOUND))
      (current-owner (get current-owner title))
      (new-transfer-id (+ (var-get transfer-counter) u1))
    )
    (asserts! (is-authorized-recorder tx-sender) ERR_RECORDER_NOT_AUTHORIZED)
    (asserts! (get is-active title) ERR_INVALID_TRANSFER)
    (asserts! (not (is-eq current-owner new-owner)) ERR_INVALID_TRANSFER)
    
    ;; Update title record
    (map-set land-titles
      { title-id: title-id }
      (merge title {
        previous-owner: (some current-owner),
        current-owner: new-owner,
        last-transfer-date: stacks-block-height,
        property-value: transfer-price
      })
    )
    
    ;; Record transfer history
    (map-set ownership-history
      { title-id: title-id, transfer-id: new-transfer-id }
      {
        from-owner: current-owner,
        to-owner: new-owner,
        transfer-date: stacks-block-height,
        transfer-price: transfer-price,
        transfer-type: transfer-type,
        document-hash: document-hash,
        recorder: tx-sender
      }
    )
    
    ;; Update owner mappings
    (map-set owner-titles
      { owner: current-owner, title-id: title-id }
      { is-current: false }
    )
    
    (map-set owner-titles
      { owner: new-owner, title-id: title-id }
      { is-current: true }
    )
    
    (var-set transfer-counter new-transfer-id)
    (ok new-transfer-id)
  )
)

;; Flag title for fraud review
(define-public (flag-title-fraud (title-id uint) (flag-reason uint))
  (let
    (
      (title (unwrap! (map-get? land-titles { title-id: title-id }) ERR_TITLE_NOT_FOUND))
    )
    (asserts! (or (is-authorized-recorder tx-sender) (is-eq tx-sender CONTRACT_OWNER)) ERR_UNAUTHORIZED)
    
    (ok (map-set land-titles
      { title-id: title-id }
      (merge title { fraud-flags: (+ (get fraud-flags title) flag-reason) })
    ))
  )
)

;; Record lien on property
(define-public (record-lien
    (title-id uint)
    (lien-id uint)
    (lienholder principal)
    (lien-amount uint)
    (lien-type (string-ascii 50))
  )
  (begin
    (asserts! (is-authorized-recorder tx-sender) ERR_RECORDER_NOT_AUTHORIZED)
    (asserts! (is-some (map-get? land-titles { title-id: title-id })) ERR_TITLE_NOT_FOUND)
    
    (ok (map-set title-liens
      { title-id: title-id, lien-id: lien-id }
      {
        lienholder: lienholder,
        lien-amount: lien-amount,
        lien-type: lien-type,
        filed-date: stacks-block-height,
        is-released: false
      }
    ))
  )
)

;; Release lien
(define-public (release-lien (title-id uint) (lien-id uint))
  (let
    (
      (lien (unwrap! (map-get? title-liens { title-id: title-id, lien-id: lien-id }) ERR_TITLE_NOT_FOUND))
    )
    (asserts! (or (is-authorized-recorder tx-sender) (is-eq tx-sender (get lienholder lien))) ERR_UNAUTHORIZED)
    
    (ok (map-set title-liens
      { title-id: title-id, lien-id: lien-id }
      (merge lien { is-released: true })
    ))
  )
)

;; Read-Only Functions

;; Get title details
(define-read-only (get-title (title-id uint))
  (map-get? land-titles { title-id: title-id })
)

;; Get ownership history
(define-read-only (get-transfer-history (title-id uint) (transfer-id uint))
  (map-get? ownership-history { title-id: title-id, transfer-id: transfer-id })
)

;; Check if owner has title
(define-read-only (check-ownership (owner principal) (title-id uint))
  (default-to false
    (get is-current (map-get? owner-titles { owner: owner, title-id: title-id }))
  )
)

;; Get lien information
(define-read-only (get-lien (title-id uint) (lien-id uint))
  (map-get? title-liens { title-id: title-id, lien-id: lien-id })
)

;; Check recorder authorization
(define-read-only (is-recorder-authorized (recorder principal))
  (is-authorized-recorder recorder)
)

;; Get current title count
(define-read-only (get-title-count)
  (ok (var-get title-counter))
)

;; Get transfer count
(define-read-only (get-transfer-count)
  (ok (var-get transfer-counter))
)

