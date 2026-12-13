import { ConfigService } from "@nestjs/config";
import { NestExpressApplication } from "@nestjs/platform-express";
import { Express, Request, Response } from "express";

/**
 * Serves the Digital Asset Links and Apple App Site Association files from the
 * domain root. Passkeys and Google Credential Manager both require these files
 * to be reachable at their canonical well-known paths.
 */
export function registerWellKnownRoutes(
  app: NestExpressApplication,
  config: ConfigService,
): void {
  const http = app.getHttpAdapter().getInstance() as Express;

  http.get(
    "/.well-known/assetlinks.json",
    (_request: Request, response: Response) => {
      const packageName = config.get<string>(
        "ANDROID_PACKAGE_NAME",
        "com.example.medisense_app",
      );
      const fingerprints = splitList(
        config.get<string>("ANDROID_SHA256_CERT_FINGERPRINTS", ""),
      );

      response
        .type("application/json")
        .set("Cache-Control", "public, max-age=300")
        .send(
          JSON.stringify(
            [
              {
                relation: [
                  "delegate_permission/common.handle_all_urls",
                  "delegate_permission/common.get_login_creds",
                ],
                target: {
                  namespace: "android_app",
                  package_name: packageName,
                  sha256_cert_fingerprints: fingerprints,
                },
              },
            ],
            null,
            2,
          ),
        );
    },
  );

  http.get(
    "/.well-known/apple-app-site-association",
    (_request: Request, response: Response) => {
      const apps = splitList(config.get<string>("APPLE_APP_IDS", ""));

      response
        .type("application/json")
        .set("Cache-Control", "public, max-age=300")
        .send(
          JSON.stringify(
            {
              webcredentials: { apps },
            },
            null,
            2,
          ),
        );
    },
  );
}

function splitList(value: string): string[] {
  return value
    .split(",")
    .map((item) => item.trim())
    .filter((item) => item.length > 0);
}
