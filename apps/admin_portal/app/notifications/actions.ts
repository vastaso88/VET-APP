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

export async function saveRecipients(form: FormData) {
  const recipients = String(form.get("recipients") ?? "").split(/[,;\n]+/).map((value) => value.trim()).filter(Boolean);
  try {
    await authenticatedAdminRequest(`${path}/recipients`, {
      method: "PUT",
      body: JSON.stringify({ recipients }),
    });
  } catch (error) {
    if (error instanceof Error && "status" in error && error.status === 422) {
      redirect("/notifications?result=recipients-invalid");
    }
    throw error;
  }
  revalidatePath("/notifications");
  redirect("/notifications?result=recipients-saved");
}

export async function sendTest() {
  let sent: boolean;
  try {
    const result = await authenticatedAdminRequest<{ email_status: string }>(`${path}/test`, {
      method: "POST",
    });
    sent = result.email_status === "sent";
  } catch (error) {
    if (error instanceof Error && "status" in error && error.status === 409) {
      redirect("/notifications?result=email-error");
    }
    throw error;
  }
  revalidatePath("/notifications");
  redirect(sent ? "/notifications?result=sent" : "/notifications?result=email-error");
}
