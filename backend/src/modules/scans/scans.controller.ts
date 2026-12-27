import { Body, Controller, Headers, HttpCode, Post } from '@nestjs/common';
import { z } from 'zod';
import { ApiError } from '../../common/http-utils.js';
import type { ScanResultDto } from '../detection/detection.types.js';
import { LlmGatewayService } from '../detection/llm-gateway.service.js';
import { PiiRedactorService } from '../detection/pii-redactor.service.js';
import { RiskCombinerService } from '../detection/risk-combiner.service.js';
import { RuleEngineService } from '../detection/rule-engine.service.js';

const ScanMessageBodySchema = z.object({
  text: z.string().trim().min(1).max(4000),
  language: z.enum(['en', 'hi', 'mr']).default('en'),
  source: z.enum(['paste', 'share']).default('paste'),
});

const FeedbackBodySchema = z.object({
  scanId: z.string().uuid().nullable().optional(),
  feedbackType: z.enum([
    'false_positive',
    'false_negative',
    'harmful_output',
    'unclear',
    'other',
  ]),
  comments: z.string().max(500).optional(),
});

@Controller('api/v1')
export class ScansController {
  private readonly redactor = new PiiRedactorService();
  private readonly ruleEngine = new RuleEngineService();
  private readonly llmGateway = new LlmGatewayService(null);
  private readonly combiner = new RiskCombinerService();

  @Post('scans/message')
  @HttpCode(200)
  async scanMessage(
    @Body() rawBody: unknown,
    @Headers('idempotency-key') idempotencyKey: string | undefined,
  ): Promise<ScanResultDto> {
    if (idempotencyKey === undefined || idempotencyKey.trim().length < 8) {
      throw new ApiError(400, 'VALIDATION_ERROR', 'Missing or invalid Idempotency-Key header.');
    }

    const parsed = ScanMessageBodySchema.safeParse(rawBody);
    if (!parsed.success) {
      throw new ApiError(400, 'VALIDATION_ERROR', 'Invalid message scan payload.');
    }

    const { text, language } = parsed.data;
    // Rule engine runs on raw in-memory text (never logged/persisted) for exact UTF-16 spans.
    const rules = this.ruleEngine.evaluate(text);
    // Only PII-redacted text ever crosses the LLM trust boundary.
    const { redactedText, signals } = this.redactor.redact(text);
    // Cost-saving & latency optimization: skip paid LLM call when free rules already hit HIGH.
    const shouldCallLlm = this.llmGateway.isConfigured && rules.riskFloor !== 'HIGH';
    const llm = shouldCallLlm
      ? await this.llmGateway.analyzeRedacted(redactedText, signals, language)
      : null;
    const llmAttempted = shouldCallLlm;

    return this.combiner.combine({
      inputType: 'message',
      language,
      rules,
      llm,
      llmAttempted,
    });
  }

  @Post('feedback')
  @HttpCode(201)
  submitFeedback(@Body() rawBody: unknown): { status: 'recorded' } {
    const parsed = FeedbackBodySchema.safeParse(rawBody);
    if (!parsed.success) {
      throw new ApiError(400, 'VALIDATION_ERROR', 'Invalid feedback payload.');
    }
    return { status: 'recorded' };
  }
}
