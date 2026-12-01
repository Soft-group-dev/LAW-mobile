import { useEffect, useRef, useState, type FormEvent } from "react";
import { nativeRequest } from "./native";

type Message = { role: "user" | "assistant"; text: string };

export default function ContractConversation({
  document,
  analysis,
}: {
  document: string;
  analysis: string;
}) {
  const [history, setHistory] = useState<Message[]>([]);
  const [draft, setDraft] = useState("");
  const [pending, setPending] = useState("");
  const [error, setError] = useState("");
  const log = useRef<HTMLDivElement>(null);

  useEffect(() => {
    if ((pending || history.length) && log.current) {
      log.current.scrollTop = log.current.scrollHeight;
    }
  }, [history, pending]);

  async function send(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const text = draft.trim();
    if (!text || pending) return;

    const question: Message = { role: "user", text };
    setPending(text);
    setError("");
    try {
      const answer = await nativeRequest<string>("contractChat", {
        text: document,
        analysis,
        messages: [...history, question].slice(-7),
      });
      setHistory([...history, question, { role: "assistant", text: answer }]);
      setDraft("");
    } catch (failure) {
      setError(failure instanceof Error ? failure.message : "Gemini javob bermadi.");
    } finally {
      setPending("");
    }
  }

  const messages: Message[] = [{ role: "assistant", text: analysis }, ...history];
  if (pending) messages.push({ role: "user", text: pending });

  return (
    <section
      className="overflow-hidden rounded-2xl border border-[#234D3C]/10 bg-white"
      aria-label="Gemini bilan suhbat"
    >
      <div
        ref={log}
        role="log"
        aria-label="Suhbat xabarlari"
        className="max-h-[40dvh] min-h-40 space-y-4 overflow-y-auto bg-[#e8f0e9] p-4 sm:p-6"
      >
        {messages.map((message, index) => (
          <article
            key={index}
            className={`rounded-2xl p-4 ${message.role === "user" ? "ml-auto w-fit max-w-[85%] bg-[#234D3C] text-white" : "bg-white"}`}
          >
            <h2 className="mb-2 text-xs font-semibold">
              {index === 0
                ? "Gemini · Shartnoma tahlili"
                : message.role === "assistant"
                  ? "Gemini"
                  : "Siz"}
            </h2>
            <p className="whitespace-pre-wrap break-words text-sm leading-6">{message.text}</p>
          </article>
        ))}
        {pending && (
          <p role="status" className="text-sm text-[#53695b]">
            Gemini javob tayyorlamoqda…
          </p>
        )}
      </div>
      <form onSubmit={(event) => void send(event)} className="border-t border-[#234D3C]/10 p-4">
        <div className="flex items-end gap-3">
          <textarea
            aria-label="Shartnoma bo‘yicha savol"
            placeholder="Shartnoma bo‘yicha savol yozing…"
            value={draft}
            onChange={(event) => setDraft(event.target.value)}
            rows={2}
            maxLength={2000}
            readOnly={Boolean(pending)}
            className="min-w-0 flex-1 resize-y rounded-xl border border-[#234D3C]/20 bg-white p-3 text-sm"
          />
          <button
            disabled={!draft.trim() || Boolean(pending)}
            className="min-h-12 rounded-xl bg-[#234D3C] px-4 text-sm font-medium text-white disabled:opacity-50"
          >
            Yuborish
          </button>
        </div>
        {error && (
          <p role="alert" className="mt-3 text-sm text-[#8A3030]">
            {error}
          </p>
        )}
      </form>
    </section>
  );
}
