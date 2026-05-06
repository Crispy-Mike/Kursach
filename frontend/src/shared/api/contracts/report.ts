import { z } from 'zod'

const ruleSchema = z
  .object({
    code: z.string().min(1),
    title: z.string().min(1).optional().nullable(),
    category: z.string().min(1).optional().nullable(),
    severity: z.string().min(1).optional().nullable(),
  })
  .passthrough()

const violationSchema = z
  .object({
    violation_id: z.string().min(1).optional().nullable(),
    code: z.string().min(1),
    message: z.string().min(1),
    severity: z.string().min(1).optional().nullable(),
    category: z.string().min(1).optional().nullable(),
    confidence: z.number().min(0).max(1).optional().nullable(),
    evidence: z.record(z.string(), z.unknown()).optional().nullable(),
  })
  .passthrough()

const recommendationSchema = z.union([
  z.string().min(1),
  z
    .object({
      code: z.string().min(1).optional(),
      message: z.string().min(1),
    })
    .passthrough(),
  z.string(),
])

export const reportResponseSchema = z
  .object({
    check_id: z.string().min(1).optional().nullable(),
    overall_status: z.string().min(1),
    determined_type: z.string().min(1).optional().nullable(),
    determined_semester: z.number().int().min(1).max(12).optional().nullable(),
    applied_rules: z.array(ruleSchema).optional().nullable(),
    violations: z.array(violationSchema).optional().nullable(),
    recommendations: z.array(recommendationSchema).optional().nullable(),
    summary: z.string().min(1).optional().nullable(),
    type: z.string().min(1).optional().nullable(),
    semester: z.number().int().min(1).max(12).optional().nullable(),
    rules: z.array(z.string().min(1)).optional().nullable(),
  })
  .passthrough()

export type ReportResponse = z.infer<typeof reportResponseSchema>
