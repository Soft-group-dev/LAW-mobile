export type Draft = { title: string; body: string; createdAt: string };
export type Law = { title: string; category: string; desc: string; url: string };
export type Reply = { text: string; sources: Law[] };
export type VideoAppointment = { date: string; time: string; room: string };
export type AppData = {
  name: string;
  phone: string;
  drafts: Draft[];
  online: boolean;
  storageError: boolean;
  videoAppointments: Record<string, VideoAppointment>;
};

type NativeResult = { value: unknown; error: string | null };

declare global {
  interface Window {
    LegalNative?: { postMessage(message: string): void };
    legalResolve?: (id: number, result: NativeResult) => void;
    legalBack?: () => void;
  }
}

let nextId = 0;
const pending = new Map<number, (result: NativeResult) => void>();

window.legalResolve = (id, result) => {
  const callback = pending.get(id);
  pending.delete(id);
  callback?.(result);
};

export const inApp = Boolean(window.LegalNative);

export function nativeRequest<T>(action: string, payload: Record<string, unknown> = {}) {
  const channel = window.LegalNative;
  if (!channel) return Promise.reject(new Error("Ilova xizmati mavjud emas."));

  return new Promise<T>((resolve, reject) => {
    const id = ++nextId;
    pending.set(id, ({ value, error }) => {
      if (error) reject(new Error(error));
      else resolve(value as T);
    });
    try {
      channel.postMessage(JSON.stringify({ id, action, payload }));
    } catch (error) {
      pending.delete(id);
      reject(error);
    }
  });
}
