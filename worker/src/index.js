const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type",
  "Content-Type": "application/json; charset=utf-8"
};

function json(data, status = 200) {
  return new Response(JSON.stringify(data), { status, headers: corsHeaders });
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (request.method === "OPTIONS") return new Response(null, { headers: corsHeaders });
    if (url.pathname !== "/chat") return json({ error: "المسار غير موجود" }, 404);
    if (request.method !== "POST") return json({ error: "استخدم POST فقط" }, 405);
    if (!env.OPENAI_API_KEY) return json({ error: "الخادم لم يُضبط بمفتاح الخدمة بعد" }, 503);

    let body;
    try { body = await request.json(); } catch { return json({ error: "طلب غير صالح" }, 400); }
    const message = typeof body.message === "string" ? body.message.trim() : "";
    if (!message || message.length > 4000) return json({ error: "الرسالة مطلوبة ويجب ألا تتجاوز 4000 حرف" }, 400);

    const history = Array.isArray(body.history) ? body.history.slice(-8) : [];
    const safeHistory = history
      .filter(item => item && ["user", "assistant"].includes(item.role) && typeof item.content === "string")
      .map(item => ({ role: item.role, content: item.content.slice(0, 2000) }));

    const input = [...safeHistory, { role: "user", content: message }];
    try {
      const controller = new AbortController();
      const timeout = setTimeout(() => controller.abort(), 25000);
      const upstream = await fetch("https://api.openai.com/v1/responses", {
        method: "POST",
        headers: {
          "Authorization": `Bearer ${env.OPENAI_API_KEY}`,
          "Content-Type": "application/json"
        },
        signal: controller.signal,
        body: JSON.stringify({
          model: env.OPENAI_MODEL || "gpt-6.2-astra",
          instructions: "أنت PRO AI، مساعد تعليمي وكتابي مفيد. أجب بلغة المستخدم، وكن واضحاً ومختصراً، ولا تدّع معرفة ما لا تعرفه.",
          input,
          max_output_tokens: 700
        })
      });
      clearTimeout(timeout);
      const result = await upstream.json();
      if (!upstream.ok) return json({ error: "خدمة الذكاء الاصطناعي رفضت الطلب. تحقق من إعداد الخادم وحالة الخدمة." }, 502);
      const reply = (result.output || [])
        .filter(item => item.type === "message")
        .flatMap(item => item.content || [])
        .filter(item => item.type === "output_text")
        .map(item => item.text || "")
        .join("\n").trim();
      if (!reply) return json({ error: "لم يصل نص في رد الخدمة" }, 502);
      return json({ reply });
    } catch {
      return json({ error: "حدث خطأ أثناء الاتصال بخدمة الذكاء الاصطناعي" }, 502);
    }
  }
};
