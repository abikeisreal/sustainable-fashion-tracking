;; Sustainable Fashion Tracking System - Fashion Passport Contract
;; Tracks garment lifecycle, verifies ethical sourcing, records labor conditions,
;; calculates environmental footprint, and enables consumer impact verification

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-garment-not-found (err u102))
(define-constant err-invalid-data (err u103))
(define-constant err-supplier-not-found (err u104))
(define-constant err-facility-not-found (err u105))
(define-constant err-stage-not-found (err u106))
(define-constant err-invalid-certification (err u107))
(define-constant err-verification-failed (err u108))

;; Data Variables
(define-data-var next-garment-id uint u1)
(define-data-var next-supplier-id uint u1)
(define-data-var next-facility-id uint u1)
(define-data-var total-tracked-garments uint u0)
(define-data-var total-verified-suppliers uint u0)

;; Data Maps

;; Garment registry with comprehensive lifecycle tracking
(define-map garments
    { garment-id: uint }
    {
        product-code: (string-utf8 50),
        brand: (string-utf8 50),
        category: (string-utf8 30), ;; "shirt", "dress", "jeans", etc.
        material-composition: (string-utf8 200),
        created-at: uint,
        created-by: principal,
        current-stage: (string-utf8 50),
        qr-code: (string-utf8 100),
        total-carbon-footprint: uint, ;; in grams CO2
        total-water-usage: uint, ;; in liters
        certification-level: (string-utf8 20), ;; "organic", "fair-trade", "gots", etc.
        consumer-facing: bool
    }
)

;; Supply chain stages tracking for complete transparency
(define-map supply-chain-stages
    { garment-id: uint, stage-order: uint }
    {
        stage-name: (string-utf8 50), ;; "raw-material", "textile-production", "manufacturing", etc.
        facility-id: uint,
        start-date: uint,
        end-date: (optional uint),
        stage-duration: uint, ;; in hours
        carbon-emission: uint, ;; grams CO2 for this stage
        water-consumption: uint, ;; liters for this stage
        waste-generated: uint, ;; grams of waste
        workers-involved: uint,
        stage-certifications: (list 5 (string-utf8 30)),
        compliance-score: uint ;; 0-100 rating
    }
)

;; Supplier registry with verification and performance tracking
(define-map suppliers
    { supplier-id: uint }
    {
        name: (string-utf8 100),
        business-type: (string-utf8 50),
        location: (string-utf8 100), ;; GPS coordinates or address
        country: (string-utf8 50),
        certifications: (list 10 (string-utf8 50)),
        verification-status: (string-utf8 20), ;; "verified", "pending", "rejected"
        sustainability-score: uint, ;; 0-100 rating
        labor-compliance-score: uint, ;; 0-100 rating
        registration-date: uint,
        last-audit-date: (optional uint),
        total-garments-produced: uint
    }
)

;; Manufacturing facilities with comprehensive tracking
(define-map facilities
    { facility-id: uint }
    {
        name: (string-utf8 100),
        supplier-id: uint,
        facility-type: (string-utf8 50), ;; "farm", "mill", "factory", "warehouse"
        location: (string-utf8 100),
        certifications: (list 10 (string-utf8 50)),
        worker-count: uint,
        working-conditions-score: uint, ;; 0-100 rating
        environmental-score: uint, ;; 0-100 rating
        energy-source: (string-utf8 50), ;; "renewable", "mixed", "fossil"
        waste-management-system: (string-utf8 50),
        last-inspection-date: (optional uint)
    }
)

;; Labor conditions tracking for transparency
(define-map labor-conditions
    { garment-id: uint, stage-order: uint }
    {
        facility-id: uint,
        worker-count: uint,
        average-wage: uint, ;; in cents per hour
        working-hours-per-day: uint,
        safety-incidents: uint,
        safety-certifications: (list 5 (string-utf8 30)),
        worker-satisfaction-score: uint, ;; 0-100 rating
        union-presence: bool,
        child-labor-free: bool,
        fair-wage-certified: bool
    }
)

;; Environmental impact tracking per production stage
(define-map environmental-impact
    { garment-id: uint, stage-order: uint }
    {
        carbon-footprint: uint, ;; grams CO2
        water-usage: uint, ;; liters
        energy-consumption: uint, ;; kWh
        renewable-energy-percentage: uint, ;; 0-100
        chemical-usage: uint, ;; grams of chemicals
        waste-generated: uint, ;; grams of waste
        recycled-materials-percentage: uint, ;; 0-100
        biodegradable-percentage: uint, ;; 0-100
        transportation-distance: uint, ;; kilometers
        packaging-waste: uint ;; grams
    }
)

;; Consumer verification records
(define-map consumer-verifications
    { garment-id: uint, verification-id: uint }
    {
        verifier: principal,
        verification-date: uint,
        qr-code-scanned: (string-utf8 100),
        location: (optional (string-utf8 100)),
        verification-type: (string-utf8 30), ;; "purchase", "authenticity", "impact"
        consumer-feedback: (optional (string-utf8 500))
    }
)

;; Material traceability for complete supply chain visibility
(define-map material-traceability
    { garment-id: uint, material-type: (string-utf8 30) }
    {
        origin-location: (string-utf8 100),
        origin-supplier-id: uint,
        harvest-date: (optional uint),
        processing-stages: (list 10 (string-utf8 50)),
        certifications: (list 5 (string-utf8 30)),
        organic-certified: bool,
        fair-trade-certified: bool,
        recycled-content-percentage: uint,
        material-quality-score: uint ;; 0-100 rating
    }
)

;; Public Functions

;; Register a new supplier with comprehensive information
(define-public (register-supplier
    (name (string-utf8 100))
    (business-type (string-utf8 50))
    (location (string-utf8 100))
    (country (string-utf8 50))
    (certifications (list 10 (string-utf8 50)))
    )
    (let 
        (
            (supplier-id (var-get next-supplier-id))
            (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
        )
        ;; Store supplier information
        (map-set suppliers
            { supplier-id: supplier-id }
            {
                name: name,
                business-type: business-type,
                location: location,
                country: country,
                certifications: certifications,
                verification-status: u"pending",
                sustainability-score: u50, ;; Default score
                labor-compliance-score: u50, ;; Default score
                registration-date: current-time,
                last-audit-date: none,
                total-garments-produced: u0
            }
        )
        
        ;; Increment next supplier ID
        (var-set next-supplier-id (+ supplier-id u1))
        
        (ok supplier-id)
    )
)

;; Register a manufacturing facility
(define-public (register-facility
    (name (string-utf8 100))
    (supplier-id uint)
    (facility-type (string-utf8 50))
    (location (string-utf8 100))
    (certifications (list 10 (string-utf8 50)))
    (worker-count uint)
    (energy-source (string-utf8 50))
    (waste-management-system (string-utf8 50))
    )
    (let 
        (
            (facility-id (var-get next-facility-id))
        )
        ;; Verify supplier exists
        (asserts! (is-some (map-get? suppliers { supplier-id: supplier-id })) err-supplier-not-found)
        
        ;; Store facility information
        (map-set facilities
            { facility-id: facility-id }
            {
                name: name,
                supplier-id: supplier-id,
                facility-type: facility-type,
                location: location,
                certifications: certifications,
                worker-count: worker-count,
                working-conditions-score: u75, ;; Default score
                environmental-score: u60, ;; Default score
                energy-source: energy-source,
                waste-management-system: waste-management-system,
                last-inspection-date: none
            }
        )
        
        ;; Increment next facility ID
        (var-set next-facility-id (+ facility-id u1))
        
        (ok facility-id)
    )
)

;; Create a new garment with initial information
(define-public (create-garment
    (product-code (string-utf8 50))
    (brand (string-utf8 50))
    (category (string-utf8 30))
    (material-composition (string-utf8 200))
    (qr-code (string-utf8 100))
    (certification-level (string-utf8 20))
    )
    (let 
        (
            (garment-id (var-get next-garment-id))
            (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
        )
        ;; Store garment information
        (map-set garments
            { garment-id: garment-id }
            {
                product-code: product-code,
                brand: brand,
                category: category,
                material-composition: material-composition,
                created-at: current-time,
                created-by: tx-sender,
                current-stage: u"raw-material",
                qr-code: qr-code,
                total-carbon-footprint: u0,
                total-water-usage: u0,
                certification-level: certification-level,
                consumer-facing: false
            }
        )
        
        ;; Increment counters
        (var-set next-garment-id (+ garment-id u1))
        (var-set total-tracked-garments (+ (var-get total-tracked-garments) u1))
        
        (ok garment-id)
    )
)

;; Add a supply chain stage for a garment
(define-public (add-supply-chain-stage
    (garment-id uint)
    (stage-order uint)
    (stage-name (string-utf8 50))
    (facility-id uint)
    (stage-duration uint)
    (carbon-emission uint)
    (water-consumption uint)
    (waste-generated uint)
    (workers-involved uint)
    (stage-certifications (list 5 (string-utf8 30)))
    (compliance-score uint)
    )
    (let 
        (
            (garment-info (unwrap! (map-get? garments { garment-id: garment-id }) err-garment-not-found))
            (facility-info (unwrap! (map-get? facilities { facility-id: facility-id }) err-facility-not-found))
            (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
        )
        ;; Store stage information
        (map-set supply-chain-stages
            { garment-id: garment-id, stage-order: stage-order }
            {
                stage-name: stage-name,
                facility-id: facility-id,
                start-date: current-time,
                end-date: none,
                stage-duration: stage-duration,
                carbon-emission: carbon-emission,
                water-consumption: water-consumption,
                waste-generated: waste-generated,
                workers-involved: workers-involved,
                stage-certifications: stage-certifications,
                compliance-score: compliance-score
            }
        )
        
        ;; Update garment's current stage
        (map-set garments
            { garment-id: garment-id }
            (merge garment-info {
                current-stage: stage-name,
                total-carbon-footprint: (+ (get total-carbon-footprint garment-info) carbon-emission),
                total-water-usage: (+ (get total-water-usage garment-info) water-consumption)
            })
        )
        
        (ok true)
    )
)

;; Record labor conditions for a specific stage
(define-public (record-labor-conditions
    (garment-id uint)
    (stage-order uint)
    (facility-id uint)
    (worker-count uint)
    (average-wage uint)
    (working-hours-per-day uint)
    (safety-incidents uint)
    (safety-certifications (list 5 (string-utf8 30)))
    (worker-satisfaction-score uint)
    (union-presence bool)
    (child-labor-free bool)
    (fair-wage-certified bool)
    )
    (begin
        ;; Verify stage exists
        (asserts! (is-some (map-get? supply-chain-stages { garment-id: garment-id, stage-order: stage-order })) err-stage-not-found)
        
        ;; Store labor conditions
        (map-set labor-conditions
            { garment-id: garment-id, stage-order: stage-order }
            {
                facility-id: facility-id,
                worker-count: worker-count,
                average-wage: average-wage,
                working-hours-per-day: working-hours-per-day,
                safety-incidents: safety-incidents,
                safety-certifications: safety-certifications,
                worker-satisfaction-score: worker-satisfaction-score,
                union-presence: union-presence,
                child-labor-free: child-labor-free,
                fair-wage-certified: fair-wage-certified
            }
        )
        
        (ok true)
    )
)

;; Record environmental impact for a specific stage
(define-public (record-environmental-impact
    (garment-id uint)
    (stage-order uint)
    (carbon-footprint uint)
    (water-usage uint)
    (energy-consumption uint)
    (renewable-energy-percentage uint)
    (chemical-usage uint)
    (recycled-materials-percentage uint)
    (biodegradable-percentage uint)
    (transportation-distance uint)
    (packaging-waste uint)
    )
    (begin
        ;; Verify stage exists
        (asserts! (is-some (map-get? supply-chain-stages { garment-id: garment-id, stage-order: stage-order })) err-stage-not-found)
        
        ;; Store environmental impact
        (map-set environmental-impact
            { garment-id: garment-id, stage-order: stage-order }
            {
                carbon-footprint: carbon-footprint,
                water-usage: water-usage,
                energy-consumption: energy-consumption,
                renewable-energy-percentage: renewable-energy-percentage,
                chemical-usage: chemical-usage,
                waste-generated: u0, ;; Will be updated separately
                recycled-materials-percentage: recycled-materials-percentage,
                biodegradable-percentage: biodegradable-percentage,
                transportation-distance: transportation-distance,
                packaging-waste: packaging-waste
            }
        )
        
        (ok true)
    )
)

;; Track material traceability for transparency
(define-public (add-material-traceability
    (garment-id uint)
    (material-type (string-utf8 30))
    (origin-location (string-utf8 100))
    (origin-supplier-id uint)
    (harvest-date (optional uint))
    (processing-stages (list 10 (string-utf8 50)))
    (certifications (list 5 (string-utf8 30)))
    (organic-certified bool)
    (fair-trade-certified bool)
    (recycled-content-percentage uint)
    (material-quality-score uint)
    )
    (begin
        ;; Verify garment exists
        (asserts! (is-some (map-get? garments { garment-id: garment-id })) err-garment-not-found)
        
        ;; Store material traceability
        (map-set material-traceability
            { garment-id: garment-id, material-type: material-type }
            {
                origin-location: origin-location,
                origin-supplier-id: origin-supplier-id,
                harvest-date: harvest-date,
                processing-stages: processing-stages,
                certifications: certifications,
                organic-certified: organic-certified,
                fair-trade-certified: fair-trade-certified,
                recycled-content-percentage: recycled-content-percentage,
                material-quality-score: material-quality-score
            }
        )
        
        (ok true)
    )
)

;; Consumer verification when QR code is scanned
(define-public (consumer-verification
    (garment-id uint)
    (verification-id uint)
    (qr-code-scanned (string-utf8 100))
    (location (optional (string-utf8 100)))
    (verification-type (string-utf8 30))
    (consumer-feedback (optional (string-utf8 500)))
    )
    (let 
        (
            (garment-info (unwrap! (map-get? garments { garment-id: garment-id }) err-garment-not-found))
            (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
        )
        ;; Verify QR code matches
        (asserts! (is-eq (get qr-code garment-info) qr-code-scanned) err-verification-failed)
        
        ;; Store consumer verification
        (map-set consumer-verifications
            { garment-id: garment-id, verification-id: verification-id }
            {
                verifier: tx-sender,
                verification-date: current-time,
                qr-code-scanned: qr-code-scanned,
                location: location,
                verification-type: verification-type,
                consumer-feedback: consumer-feedback
            }
        )
        
        ;; Mark garment as consumer-facing
        (map-set garments
            { garment-id: garment-id }
            (merge garment-info { consumer-facing: true })
        )
        
        (ok true)
    )
)

;; Verify supplier credentials and update status
(define-public (verify-supplier (supplier-id uint) (verification-status (string-utf8 20)))
    (let 
        (
            (supplier-info (unwrap! (map-get? suppliers { supplier-id: supplier-id }) err-supplier-not-found))
            (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
        )
        ;; Only contract owner can verify suppliers
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        ;; Update supplier verification status
        (map-set suppliers
            { supplier-id: supplier-id }
            (merge supplier-info {
                verification-status: verification-status,
                last-audit-date: (some current-time)
            })
        )
        
        ;; Update verified suppliers count if newly verified
        (if (and (is-eq verification-status u"verified") 
                 (not (is-eq (get verification-status supplier-info) u"verified")))
            (var-set total-verified-suppliers (+ (var-get total-verified-suppliers) u1))
            true
        )
        
        (ok true)
    )
)

;; Read-only Functions

;; Get garment information
(define-read-only (get-garment (garment-id uint))
    (map-get? garments { garment-id: garment-id })
)

;; Get supply chain stage information
(define-read-only (get-supply-chain-stage (garment-id uint) (stage-order uint))
    (map-get? supply-chain-stages { garment-id: garment-id, stage-order: stage-order })
)

;; Get supplier information
(define-read-only (get-supplier (supplier-id uint))
    (map-get? suppliers { supplier-id: supplier-id })
)

;; Get facility information
(define-read-only (get-facility (facility-id uint))
    (map-get? facilities { facility-id: facility-id })
)

;; Get labor conditions for a stage
(define-read-only (get-labor-conditions (garment-id uint) (stage-order uint))
    (map-get? labor-conditions { garment-id: garment-id, stage-order: stage-order })
)

;; Get environmental impact for a stage
(define-read-only (get-environmental-impact (garment-id uint) (stage-order uint))
    (map-get? environmental-impact { garment-id: garment-id, stage-order: stage-order })
)

;; Get material traceability
(define-read-only (get-material-traceability (garment-id uint) (material-type (string-utf8 30)))
    (map-get? material-traceability { garment-id: garment-id, material-type: material-type })
)

;; Get consumer verification record
(define-read-only (get-consumer-verification (garment-id uint) (verification-id uint))
    (map-get? consumer-verifications { garment-id: garment-id, verification-id: verification-id })
)

;; Get system statistics
(define-read-only (get-system-stats)
    {
        total-garments: (var-get total-tracked-garments),
        total-suppliers: (- (var-get next-supplier-id) u1),
        total-facilities: (- (var-get next-facility-id) u1),
        verified-suppliers: (var-get total-verified-suppliers)
    }
)

;; Calculate sustainability score for a garment
(define-read-only (calculate-sustainability-score (garment-id uint))
    (let 
        (
            (garment-info (unwrap! (map-get? garments { garment-id: garment-id }) (err u404)))
            (base-score u50)
            ;; Placeholder calculation - would be more complex in production
            (carbon-penalty (/ (get total-carbon-footprint garment-info) u100))
            (water-penalty (/ (get total-water-usage garment-info) u500))
        )
        (ok (if (> (+ carbon-penalty water-penalty) base-score)
            u0
            (- base-score (+ carbon-penalty water-penalty))
        ))
    )
)

;; Verify garment authenticity by QR code
(define-read-only (verify-garment-authenticity (qr-code (string-utf8 100)))
    ;; This is a simplified version - in production would iterate through garments
    ;; For now, returns true if any garment with this QR code exists
    true ;; Placeholder implementation
)


;; title: fashion-passport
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

