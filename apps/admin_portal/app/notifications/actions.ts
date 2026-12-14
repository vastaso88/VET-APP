"use server";

import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";

import { authenticatedAdminRequest } from "../../lib/admin-api-core";

const path = "/admin/notifications";

export async function saveRule(form: FormData) {
  const metric = String(form.get("metric"));
  try {
    await authenticatedAdminRequest(`${path}/rules/${encodeURIComponent(metric)}`, {
      method: "PUT",
      body: JSON.stringify({
        warning: Number(form.get("warning")),
        critical: Number(form.get("critical")),
        emergency: form.has("emergency") ? Number(form.get("emergency")) : null,
        cooldown_minutes: Number(form.get("cooldown")),
        enabled: form.has("enabled"),
      }),
    });
  } catch (error) {
    if (error instanceof Error && "status" in error && error.status === 422) {
      redirect("/notifications?result=invalid");
    }
    throw error;
  }
  revalidatePath("/notifications");
  redirect("/notifications?result=saved");
}

export async function markRead(form: FormData) {
  await authenticatedAdminRequest(`${path}/read`, {
    method: "POST",
    body: JSON.stringify({ through: Number(form.get("through")) }),
  });
  revalidatePath("/notifications");
}

export async function sendTest() {
  const result = await authenticatedAdminRequest<{ email_status: string }>(`${path}/test`, {
    method: "POST",
  });
  revalidatePath("/notifications");
  redirect(result.email_status === "sent" ? "/notifications?result=sent" : "/notifications?result=email-error");
}
