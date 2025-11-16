(define-constant contract-owner tx-sender)
(define-constant err-unauthorized (err u1))
(define-constant err-invalid-tech (err u2))
(define-constant err-tech-not-found (err u3))
(define-constant err-invalid-stage (err u4))
(define-constant err-low-readiness (err u5))

(define-data-var total-technologies uint u0)
(define-data-var total-assessments uint u0)
(define-data-var total-commercialization-plans uint u0)

(define-map technologies
  { tech-id: uint }
  {
    name: (string-ascii 64),
    category: (string-ascii 32),
    developer: principal,
    readiness-level: uint,
    status: (string-ascii 16)
  }
)

(define-map technology-assessments
  { assessment-id: uint }
  {
    tech-id: uint,
    innovation-score: uint,
    market-potential: uint,
    environmental-impact: uint,
    assessor: principal
  }
)

(define-map regulatory-status
  { tech-id: uint }
  {
    approved-regions: uint,
    pending-approvals: uint,
    approval-timeline: uint,
    complexity-level: uint
  }
)

(define-map commercialization-plans
  { plan-id: uint }
  {
    tech-id: uint,
    target-market: (string-ascii 32),
    estimated-timeline: uint,
    required-investment: uint,
    stakeholder-count: uint
  }
)

(define-public (register-technology (name (string-ascii 64)) (category (string-ascii 32)) (readiness uint))
  (begin
    (asserts! (and (>= readiness u1) (<= readiness u9)) err-invalid-stage)
    (let ((tech-id (+ (var-get total-technologies) u1)))
      (map-set technologies
        { tech-id: tech-id }
        {
          name: name,
          category: category,
          developer: tx-sender,
          readiness-level: readiness,
          status: "registered"
        }
      )
      (var-set total-technologies tech-id)
      (ok tech-id)
    )
  )
)

(define-public (submit-technology-assessment (tech-id uint) (innovation uint) (market-potential uint) (impact uint))
  (begin
    (asserts! (is-some (map-get? technologies { tech-id: tech-id })) err-tech-not-found)
    (asserts! (and (>= innovation u1) (<= innovation u10)) err-invalid-stage)
    (let ((assessment-id (+ (var-get total-assessments) u1)))
      (map-set technology-assessments
        { assessment-id: assessment-id }
        {
          tech-id: tech-id,
          innovation-score: innovation,
          market-potential: market-potential,
          environmental-impact: impact,
          assessor: tx-sender
        }
      )
      (var-set total-assessments assessment-id)
      (ok assessment-id)
    )
  )
)

(define-public (update-regulatory-status (tech-id uint) (approved uint) (pending uint) (timeline uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-unauthorized)
    (asserts! (is-some (map-get? technologies { tech-id: tech-id })) err-tech-not-found)
    (map-set regulatory-status
      { tech-id: tech-id }
      {
        approved-regions: approved,
        pending-approvals: pending,
        approval-timeline: timeline,
        complexity-level: u3
      }
    )
    (ok true)
  )
)

(define-public (create-commercialization-plan (tech-id uint) (market (string-ascii 32)) (timeline uint) (investment uint))
  (begin
    (asserts! (is-some (map-get? technologies { tech-id: tech-id })) err-tech-not-found)
    (let ((tech (unwrap! (map-get? technologies { tech-id: tech-id }) err-tech-not-found))
          (plan-id (+ (var-get total-commercialization-plans) u1)))
      (asserts! (>= (get readiness-level tech) u6) err-low-readiness)
      (map-set commercialization-plans
        { plan-id: plan-id }
        {
          tech-id: tech-id,
          target-market: market,
          estimated-timeline: timeline,
          required-investment: investment,
          stakeholder-count: u0
        }
      )
      (var-set total-commercialization-plans plan-id)
      (ok plan-id)
    )
  )
)

(define-read-only (get-technology (tech-id uint))
  (map-get? technologies { tech-id: tech-id })
)

(define-read-only (get-assessment (assessment-id uint))
  (map-get? technology-assessments { assessment-id: assessment-id })
)

(define-read-only (get-regulatory-info (tech-id uint))
  (map-get? regulatory-status { tech-id: tech-id })
)

(define-read-only (get-commercialization-plan (plan-id uint))
  (map-get? commercialization-plans { plan-id: plan-id })
)

