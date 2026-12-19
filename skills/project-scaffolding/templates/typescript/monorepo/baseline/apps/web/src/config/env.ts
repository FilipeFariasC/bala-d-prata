import { z } from "zod";

const clientEnvironmentSchema = z.object({
  VITE_APP_TITLE: z.string().min(1).default("__PROJECT_TITLE__"),
});

export type ClientEnvironment = z.infer<typeof clientEnvironmentSchema>;

export function loadClientConfig(source: Record<string, unknown>): ClientEnvironment {
  const result = clientEnvironmentSchema.safeParse(source);
  if (!result.success) {
    const details = result.error.issues.map((issue) => `${issue.path.join(".")}: ${issue.message}`);
    throw new Error(`Invalid client configuration:\n${details.join("\n")}`);
  }
  return result.data;
}
