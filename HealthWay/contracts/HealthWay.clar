;; HealthWay - Decentralized Medical Records Platform
;; A secure platform for managing and verifying medical records and patient data

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-hospital-exists (err u102))
(define-constant err-hospital-not-found (err u103))
(define-constant err-patient-not-found (err u104))
(define-constant err-record-exists (err u105))
(define-constant err-record-not-found (err u106))
(define-constant err-invalid-status (err u107))
(define-constant err-already-certified (err u108))
(define-constant err-not-hospital (err u109))

;; Data Variables
(define-data-var hospital-count uint u0)
(define-data-var record-count uint u0)
(define-data-var patient-count uint u0)

;; Data Maps
(define-map hospitals
  principal
  {
    facility-name: (string-ascii 100),
    license-number: (string-ascii 50),
    certified: bool,
    registered-at: uint
  }
)

(define-map patients
  principal
  {
    full-name: (string-ascii 100),
    patient-id: (string-ascii 50),
    primary-hospital: principal,
    registered-at: uint
  }
)

(define-map medical-records
  uint
  {
    patient: principal,
    hospital: principal,
    record-type: (string-ascii 50),
    diagnosis: (string-ascii 100),
    treatment: (string-ascii 100),
    visit-date: uint,
    discharge-date: uint,
    severity: (string-ascii 10),
    certified: bool,
    ipfs-hash: (string-ascii 100)
  }
)

(define-map patient-records
  principal
  (list 100 uint)
)

(define-map hospital-records
  principal
  (list 1000 uint)
)

;; Private Functions
(define-private (is-hospital (address principal))
  (is-some (map-get? hospitals address))
)

(define-private (is-certified-hospital (address principal))
  (match (map-get? hospitals address)
    hospital (get certified hospital)
    false
  )
)

;; Public Functions

;; Register a hospital
(define-public (register-hospital (facility-name (string-ascii 100)) (license-number (string-ascii 50)))
  (let
    (
      (hospital-exists (is-some (map-get? hospitals tx-sender)))
    )
    (asserts! (not hospital-exists) err-hospital-exists)
    (map-set hospitals tx-sender
      {
        facility-name: facility-name,
        license-number: license-number,
        certified: false,
        registered-at: stacks-block-height
      }
    )
    (var-set hospital-count (+ (var-get hospital-count) u1))
    (ok true)
  )
)

;; Certify a hospital (only contract owner)
(define-public (certify-hospital (hospital principal))
  (let
    (
      (hospital-data (map-get? hospitals hospital))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-some hospital-data) err-hospital-not-found)
    (map-set hospitals hospital
      (merge (unwrap-panic hospital-data) {certified: true})
    )
    (ok true)
  )
)

;; Register a patient
(define-public (register-patient 
  (patient principal)
  (full-name (string-ascii 100))
  (patient-id (string-ascii 50))
)
  (let
    (
      (is-certified (is-certified-hospital tx-sender))
    )
    (asserts! is-certified err-not-hospital)
    (map-set patients patient
      {
        full-name: full-name,
        patient-id: patient-id,
        primary-hospital: tx-sender,
        registered-at: stacks-block-height
      }
    )
    (var-set patient-count (+ (var-get patient-count) u1))
    (ok true)
  )
)

;; Create a medical record
(define-public (create-medical-record
  (patient principal)
  (record-type (string-ascii 50))
  (diagnosis (string-ascii 100))
  (treatment (string-ascii 100))
  (discharge-date uint)
  (severity (string-ascii 10))
  (ipfs-hash (string-ascii 100))
)
  (let
    (
      (is-certified (is-certified-hospital tx-sender))
      (patient-data (map-get? patients patient))
      (new-record-id (+ (var-get record-count) u1))
      (current-patient-records (default-to (list) (map-get? patient-records patient)))
      (current-hospital-records (default-to (list) (map-get? hospital-records tx-sender)))
    )
    (asserts! is-certified err-not-hospital)
    (asserts! (is-some patient-data) err-patient-not-found)
    (map-set medical-records new-record-id
      {
        patient: patient,
        hospital: tx-sender,
        record-type: record-type,
        diagnosis: diagnosis,
        treatment: treatment,
        visit-date: stacks-block-height,
        discharge-date: discharge-date,
        severity: severity,
        certified: true,
        ipfs-hash: ipfs-hash
      }
    )
    (map-set patient-records patient
      (unwrap-panic (as-max-len? (append current-patient-records new-record-id) u100))
    )
    (map-set hospital-records tx-sender
      (unwrap-panic (as-max-len? (append current-hospital-records new-record-id) u1000))
    )
    (var-set record-count new-record-id)
    (ok new-record-id)
  )
)

;; Read-only Functions

;; Get hospital details
(define-read-only (get-hospital (hospital principal))
  (ok (map-get? hospitals hospital))
)

;; Get patient details
(define-read-only (get-patient (patient principal))
  (ok (map-get? patients patient))
)

;; Get medical record details
(define-read-only (get-medical-record (record-id uint))
  (ok (map-get? medical-records record-id))
)

;; Get all records for a patient
(define-read-only (get-patient-records (patient principal))
  (ok (map-get? patient-records patient))
)

;; Get all records created by a hospital
(define-read-only (get-hospital-records (hospital principal))
  (ok (map-get? hospital-records hospital))
)

;; Get total counts
(define-read-only (get-hospital-count)
  (ok (var-get hospital-count))
)

(define-read-only (get-record-count)
  (ok (var-get record-count))
)

(define-read-only (get-patient-count)
  (ok (var-get patient-count))
)

;; Verify if an address is a certified hospital
(define-read-only (check-hospital-certified (hospital principal))
  (ok (is-certified-hospital hospital))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)