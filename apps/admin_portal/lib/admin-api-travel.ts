import {
  authenticatedAdminRequest,
  isAdminApiUnavailable,
  requireAdminSession,
} from "./admin-api-core";
import type { CountryDocumentation } from "./travel-documentation";

/** Null while the API in use is older than this page, or cannot be reached. */
export async function getTravelDocumentation(): Promise<CountryDocumentation[] | null> {
  await requireAdminSession();
  try {
    const body = await authenticatedAdminRequest<{ countries: CountryDocumentation[] }>(
      "/admin/travel/documentation",
    );
    return body.countries;
  } catch (error) {
    // Only our own failures: anything else (a redirect to the sign-in page) must go through.
    if (isAdminApiUnavailable(error)) return null;
    throw error;
  }
}
