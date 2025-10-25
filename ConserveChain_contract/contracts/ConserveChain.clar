;; title: ConserveChain
;; version: 1.0.0
;; summary: Natural resource protection framework with wildlife management
;; description: A comprehensive smart contract for managing protected areas, wildlife species,
;;              conservation activities, and authorized conservationists on the Stacks blockchain.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-not-found (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-invalid-params (err u105))

;; Conservation status levels
(define-constant status-critical u1)
(define-constant status-endangered u2)
(define-constant status-vulnerable u3)
(define-constant status-stable u4)

;; data vars
;;
(define-data-var reserve-counter uint u0)
(define-data-var species-counter uint u0)
(define-data-var activity-counter uint u0)
(define-data-var sighting-counter uint u0)

;; data maps
;;

;; Map of authorized conservationists/rangers
(define-map conservationists
  principal
  {
    name: (string-ascii 100),
    role: (string-ascii 50),
    authorized: bool,
    registered-at: uint
  }
)

;; Map of protected areas/reserves
(define-map reserves
  uint
  {
    name: (string-ascii 100),
    location: (string-ascii 200),
    area-size: uint, ;; in hectares
    manager: principal,
    established-at: uint,
    active: bool
  }
)

;; Map of wildlife species
(define-map species
  uint
  {
    common-name: (string-ascii 100),
    scientific-name: (string-ascii 100),
    conservation-status: uint,
    population-estimate: uint,
    registered-by: principal,
    registered-at: uint
  }
)

;; Map of conservation activities
(define-map activities
  uint
  {
    reserve-id: uint,
    activity-type: (string-ascii 50), ;; e.g., "patrol", "habitat-restoration", "anti-poaching"
    description: (string-ascii 500),
    conducted-by: principal,
    timestamp: uint,
    verified: bool
  }
)

;; Map of wildlife sightings
(define-map sightings
  uint
  {
    species-id: uint,
    reserve-id: uint,
    count: uint,
    location-notes: (string-ascii 200),
    reported-by: principal,
    timestamp: uint,
    verified: bool
  }
)

;; Map to track species in reserves (many-to-many relationship)
(define-map reserve-species
  {reserve-id: uint, species-id: uint}
  {present: bool, last-updated: uint}
)

;; public functions
;;

;; Register a new conservationist/ranger
(define-public (register-conservationist (name (string-ascii 100)) (role (string-ascii 50)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none (map-get? conservationists tx-sender)) err-already-exists)
    (ok (map-set conservationists tx-sender
      {
        name: name,
        role: role,
        authorized: true,
        registered-at: stacks-block-height
      }
    ))
  )
)

;; Authorize or deauthorize a conservationist
(define-public (set-conservationist-authorization (conservationist principal) (authorized bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (match (map-get? conservationists conservationist)
      conservationist-data (ok (map-set conservationists conservationist
        (merge conservationist-data {authorized: authorized})
      ))
      err-not-found
    )
  )
)

;; Register a new protected reserve
(define-public (register-reserve
  (name (string-ascii 100))
  (location (string-ascii 200))
  (area-size uint)
  (manager principal))
  (let
    (
      (new-reserve-id (+ (var-get reserve-counter) u1))
    )
    (asserts! (is-authorized tx-sender) err-not-authorized)
    (var-set reserve-counter new-reserve-id)
    (ok (map-set reserves new-reserve-id
      {
        name: name,
        location: location,
        area-size: area-size,
        manager: manager,
        established-at: stacks-block-height,
        active: true
      }
    ))
  )
)

;; Update reserve status (active/inactive)
(define-public (update-reserve-status (reserve-id uint) (active bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (match (map-get? reserves reserve-id)
      reserve-data (ok (map-set reserves reserve-id
        (merge reserve-data {active: active})
      ))
      err-not-found
    )
  )
)

;; Register a new species
(define-public (register-species
  (common-name (string-ascii 100))
  (scientific-name (string-ascii 100))
  (conservation-status uint)
  (population-estimate uint))
  (let
    (
      (new-species-id (+ (var-get species-counter) u1))
    )
    (asserts! (is-authorized tx-sender) err-not-authorized)
    (asserts! (is-valid-status conservation-status) err-invalid-status)
    (var-set species-counter new-species-id)
    (ok (map-set species new-species-id
      {
        common-name: common-name,
        scientific-name: scientific-name,
        conservation-status: conservation-status,
        population-estimate: population-estimate,
        registered-by: tx-sender,
        registered-at: stacks-block-height
      }
    ))
  )
)

;; Update species conservation status and population
(define-public (update-species-data
  (species-id uint)
  (conservation-status uint)
  (population-estimate uint))
  (begin
    (asserts! (is-authorized tx-sender) err-not-authorized)
    (asserts! (is-valid-status conservation-status) err-invalid-status)
    (match (map-get? species species-id)
      species-data (ok (map-set species species-id
        (merge species-data {
          conservation-status: conservation-status,
          population-estimate: population-estimate
        })
      ))
      err-not-found
    )
  )
)

;; Link a species to a reserve
(define-public (add-species-to-reserve (reserve-id uint) (species-id uint))
  (begin
    (asserts! (is-authorized tx-sender) err-not-authorized)
    (asserts! (is-some (map-get? reserves reserve-id)) err-not-found)
    (asserts! (is-some (map-get? species species-id)) err-not-found)
    (ok (map-set reserve-species
      {reserve-id: reserve-id, species-id: species-id}
      {present: true, last-updated: stacks-block-height}
    ))
  )
)

;; Record a conservation activity
(define-public (record-activity
  (reserve-id uint)
  (activity-type (string-ascii 50))
  (description (string-ascii 500)))
  (let
    (
      (new-activity-id (+ (var-get activity-counter) u1))
    )
    (asserts! (is-authorized tx-sender) err-not-authorized)
    (asserts! (is-some (map-get? reserves reserve-id)) err-not-found)
    (var-set activity-counter new-activity-id)
    (ok (map-set activities new-activity-id
      {
        reserve-id: reserve-id,
        activity-type: activity-type,
        description: description,
        conducted-by: tx-sender,
        timestamp: stacks-block-height,
        verified: false
      }
    ))
  )
)

;; Verify a conservation activity
(define-public (verify-activity (activity-id uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (match (map-get? activities activity-id)
      activity-data (ok (map-set activities activity-id
        (merge activity-data {verified: true})
      ))
      err-not-found
    )
  )
)

;; Report a wildlife sighting
(define-public (report-sighting
  (species-id uint)
  (reserve-id uint)
  (count uint)
  (location-notes (string-ascii 200)))
  (let
    (
      (new-sighting-id (+ (var-get sighting-counter) u1))
    )
    (asserts! (is-authorized tx-sender) err-not-authorized)
    (asserts! (is-some (map-get? species species-id)) err-not-found)
    (asserts! (is-some (map-get? reserves reserve-id)) err-not-found)
    (asserts! (> count u0) err-invalid-params)
    (var-set sighting-counter new-sighting-id)
    (ok (map-set sightings new-sighting-id
      {
        species-id: species-id,
        reserve-id: reserve-id,
        count: count,
        location-notes: location-notes,
        reported-by: tx-sender,
        timestamp: stacks-block-height,
        verified: false
      }
    ))
  )
)

;; Verify a wildlife sighting
(define-public (verify-sighting (sighting-id uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (match (map-get? sightings sighting-id)
      sighting-data (ok (map-set sightings sighting-id
        (merge sighting-data {verified: true})
      ))
      err-not-found
    )
  )
)

;; read only functions
;;

;; Check if a principal is authorized
(define-read-only (is-authorized (user principal))
  (match (map-get? conservationists user)
    conservationist-data (get authorized conservationist-data)
    false
  )
)

;; Validate conservation status
(define-read-only (is-valid-status (status uint))
  (or
    (is-eq status status-critical)
    (is-eq status status-endangered)
    (is-eq status status-vulnerable)
    (is-eq status status-stable)
  )
)

;; Get conservationist details
(define-read-only (get-conservationist (user principal))
  (ok (map-get? conservationists user))
)

;; Get reserve details
(define-read-only (get-reserve (reserve-id uint))
  (ok (map-get? reserves reserve-id))
)

;; Get species details
(define-read-only (get-species (species-id uint))
  (ok (map-get? species species-id))
)

;; Get activity details
(define-read-only (get-activity (activity-id uint))
  (ok (map-get? activities activity-id))
)

;; Get sighting details
(define-read-only (get-sighting (sighting-id uint))
  (ok (map-get? sightings sighting-id))
)

;; Check if species is present in reserve
(define-read-only (is-species-in-reserve (reserve-id uint) (species-id uint))
  (ok (map-get? reserve-species {reserve-id: reserve-id, species-id: species-id}))
)

;; Get current counters
(define-read-only (get-counters)
  (ok {
    reserves: (var-get reserve-counter),
    species: (var-get species-counter),
    activities: (var-get activity-counter),
    sightings: (var-get sighting-counter)
  })
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)

;; private functions
;;
