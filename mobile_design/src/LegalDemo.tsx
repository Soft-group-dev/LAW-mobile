import { useEffect, useRef, useState, type ComponentType } from "react";
import ContractConversation from "./ContractConversation";
import {
  inApp,
  nativeRequest,
  type AppData,
  type Draft,
  type Law,
  type Reply,
  type VideoAppointment,
} from "./native";

type SculptureProps = { variant?: number; hero?: boolean; paused?: boolean };
const tools = [
  {
    name: "AI Lawyer",
    title: "AI yordamchi",
    desc: "Huquqiy savollaringizga sodda javoblar.",
    icon: "chat",
    label: "Savolingizni yozing",
    placeholder: "Masalan: ish haqim o‘z vaqtida to‘lanmasa nima qilaman?",
    action: "Savolni tahlil qilish",
  },
  {
    name: "AI Document",
    title: "Hujjat tayyorlash",
    desc: "Ariza va shikoyat uchun birinchi qadam.",
    icon: "file",
    label: "Vaziyatni tasvirlang",
    placeholder: "Kimga, kimdan va qaysi masala bo‘yicha?",
    action: "Loyiha tayyorlash",
  },
  {
    name: "AI Law Search",
    title: "Qonunlar",
    desc: "Kerakli huquqiy ma’lumotni toping.",
    icon: "search",
    label: "Qidiruv mavzusi",
    placeholder: "Mehnat, oila, iste’molchi yoki shartnoma…",
    action: "Qonunlarni qidirish",
  },
  {
    name: "AI Contract",
    title: "Shartnoma tahlili",
    desc: "Muhim bandlarni e’tibordan chetda qoldirmang.",
    icon: "shield",
    label: "Shartnoma matni",
    placeholder: "Tahlil qilish uchun shartnoma matnini kiriting…",
    action: "Gemini bilan tahlil qilish",
  },
  {
    name: "AI Translator",
    title: "AI tarjimon",
    desc: "Huquqiy matnlarni tushunish osonroq.",
    icon: "language",
    label: "Tarjima qilinadigan matn",
    placeholder: "Matn kiriting yoki quyidagi namuna bilan sinab ko‘ring…",
    action: "Namuna tarjimasini ko‘rish",
  },
  {
    name: "AI Legal Education",
    title: "Huquqiy ta’lim",
    desc: "Huquqingizni biling. Ishonch bilan harakat qiling.",
    icon: "book",
    label: "",
    placeholder: "",
    action: "",
  },
  {
    name: "Lawyer Marketplace",
    title: "Advokat topish",
    desc: "To‘g‘ri mutaxassis bilan keyingi qadam.",
    icon: "people",
    label: "",
    placeholder: "",
    action: "",
  },
];
const lawyers = [
  {
    name: "Azizbek Karimov",
    initials: "AK",
    field: "Mehnat huquqi",
    rating: "4.9",
    reviews: 520,
    price: "250 000",
    years: 12,
  },
  {
    name: "Mehriniso Raximova",
    initials: "MR",
    field: "Oilaviy huquq",
    rating: "4.8",
    reviews: 413,
    price: "300 000",
    years: 9,
  },
  {
    name: "Javlonbek Sultonov",
    initials: "JS",
    field: "Fuqarolik huquqi",
    rating: "4.7",
    reviews: 390,
    price: "200 000",
    years: 8,
  },
];
const laws = [
  {
    title: "Mehnat kodeksi",
    category: "Mehnat",
    desc: "Mehnat shartnomasi, ish vaqti, ish haqi va xodimning asosiy huquqlari.",
    query: "ish ishchi xodim maosh haq",
  },
  {
    title: "Oila kodeksi",
    category: "Oila",
    desc: "Nikoh, oila a’zolarining huquqlari va aliment masalalari.",
    query: "nikoh ajrim farzand aliment",
  },
  {
    title: "Fuqarolik kodeksi",
    category: "Shartnoma",
    desc: "Bitimlar, majburiyatlar, mulk va shartnoma munosabatlari.",
    query: "ijara qarz mulk uy",
  },
  {
    title: "Iste’molchilarning huquqlarini himoya qilish to‘g‘risida",
    category: "Iste’molchi",
    desc: "Tovar sifati, xizmatlar va xaridorning huquqlariga oid ma’lumotlar.",
    query: "tovar xarid sifat qaytarish",
  },
];
const lessons = [
  {
    title: "Mehnat huquqingizni biling",
    length: "5 daqiqa",
    body: "Mehnat munosabatlarida yozma shartnoma, kelishilgan vazifa va ish haqi shartlari muhim. Hujjat nusxalarini saqlang. Nizo yuzaga kelsa, holatni tasdiqlovchi yozishmalar va to‘lov ma’lumotlarini yig‘ing.",
    question: "Ishga kirishda qaysi hujjat muhim?",
    options: ["Yozma mehnat shartnomasi", "Faqat og‘zaki kelishuv", "Ijtimoiy tarmoqdagi xabar"],
    answer: 0,
  },
  {
    title: "Shartnomani ongli o‘qing",
    length: "4 daqiqa",
    body: "Imzolashdan oldin tomonlar, to‘lov, muddat, javobgarlik va bekor qilish shartlarini tekshiring. Noaniq bandlarga yozma izoh so‘rang. Ushbu dars umumiy ma’lumot bo‘lib, individual yuridik maslahat emas.",
    question: "Noaniq band uchrasa nima qilish kerak?",
    options: ["O‘qimasdan imzolash", "Yozma tushuntirish so‘rash", "Bandni e’tiborsiz qoldirish"],
    answer: 1,
  },
  {
    title: "Xaridor sifatidagi huquqlaringiz",
    length: "3 daqiqa",
    body: "Xarid cheki, kafolat hujjati va sotuvchi bilan yozishmalarni saqlang. Muammo bo‘lsa, talabingizni aniq ifodalab yozma murojaat tayyorlang. Tartib va muddatlar holatga qarab farq qiladi; amaldagi qonun matnini tekshiring.",
    question: "Xariddan keyin nimani saqlash foydali?",
    options: ["Faqat mahsulot qutisini", "Hech narsani", "Chek va kafolat hujjatini"],
    answer: 2,
  },
];

function Glyph({ name, size = 22 }: { name: string; size?: number }) {
  const paths: Record<string, string> = {
    arrow: "M5 12h14m-5-5 5 5-5 5",
    back: "M19 12H5m5-5-5 5 5 5",
    chat: "M20 11a8 8 0 0 1-8 8H4l-2 2V11a9 9 0 0 1 18 0Z",
    file: "M6 3h8l4 4v14H6V3Zm8 0v5h4M9 12h6m-6 4h6",
    search: "M17 17l4 4M18 10a8 8 0 1 1-16 0 8 8 0 0 1 16 0",
    shield: "M12 3 3 7v5c0 5 9 9 9 9s9-4 9-9V7l-9-4Zm-4 9 3 3 5-6",
    language: "M3 5h12M9 3v2M5 5c0 7 9 11 9 11M13 5C12 12 3 16 3 16m12 5 4-11 4 11m-7-3h6",
    book: "M12 6C9 4 6 4 3 5v14c3-1 6-1 9 1 3-2 6-2 9-1V5c-3-1-6-1-9 1Zm0 0v14",
    people:
      "M3 21v-2c0-5 12-5 12 0v2m2-12c5 0 6 4 6 7M13 7a4 4 0 1 1-8 0 4 4 0 0 1 8 0m4-4a4 4 0 0 1 0 8",
    grid: "M3 3h7v7H3V3Zm11 0h7v7h-7V3ZM3 14h7v7H3v-7Zm11 0h7v7h-7v-7Z",
    user: "M4 21c0-8 16-8 16 0M16 7a4 4 0 1 1-8 0 4 4 0 0 1 8 0",
    check: "m5 12 4 4L19 6",
    close: "m6 6 12 12M6 18 18 6",
    video: "M3 6h12v12H3V6Zm12 4 6-3v10l-6-3",
    download: "M12 3v12m-5-5 5 5 5-5M4 17v4h16v-4",
  };
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="1.5"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
    >
      <path d={paths[name] || paths.grid} />
    </svg>
  );
}
const primary =
  "inline-flex min-h-12 items-center justify-center gap-3 rounded-xl bg-[#234D3C] px-6 text-sm font-medium text-white transition-colors hover:bg-[#173d2c]";
const secondary =
  "inline-flex min-h-11 items-center justify-center gap-2 rounded-xl border border-[#234D3C]/20 px-4 text-sm hover:bg-[#DDEEE3]";
const field =
  "mt-2 min-h-12 w-full rounded-xl border border-[#234D3C]/20 bg-white p-3 text-sm text-[#234D3C]";

function Startup({
  ready,
  Sculpture,
}: {
  ready: boolean;
  Sculpture: ComponentType<SculptureProps>;
}) {
  const [playing, setPlaying] = useState(false);
  const [finished, setFinished] = useState(false);

  useEffect(() => {
    if (!ready) return;
    let disposed = false;
    let frame = 0;
    void document.fonts.ready.then(() => {
      if (disposed) return;
      // Give the WebView a paint with the first pose before starting the clock.
      frame = requestAnimationFrame(() => {
        frame = requestAnimationFrame(() => setPlaying(true));
      });
    });
    return () => {
      disposed = true;
      cancelAnimationFrame(frame);
    };
  }, [ready]);

  if (finished) return null;

  return (
    <div
      className="startup pointer-events-none fixed inset-0 z-50 flex flex-col items-center justify-center bg-[#F8FBF8]"
      aria-label="LEGAL AI kirish animatsiyasi"
      data-playing={playing}
      onAnimationEnd={(event) => {
        if (event.target === event.currentTarget && event.animationName === "startup-exit") {
          setFinished(true);
        }
      }}
    >
      <div className="startup-sculpture h-72 w-80 max-w-full">
        <Sculpture key={playing ? "playing" : "waiting"} paused={!playing} />
      </div>
      <div className="overflow-hidden">
        <div className="startup-wordmark text-3xl tracking-[.28em]">LEGAL AI</div>
      </div>
      <span className="mt-5 text-xs tracking-[.18em]">HUQUQINGIZ. HIMOYANGIZ. KELAJAGINGIZ.</span>
    </div>
  );
}

export default function LegalDemo({ Sculpture }: { Sculpture: ComponentType<SculptureProps> }) {
  const [startupReady, setStartupReady] = useState(!inApp);
  const [page, setPage] = useState("Asosiy");
  const [active, setActive] = useState<number | null>(null);
  const [paused, setPaused] = useState(false);
  const [text, setText] = useState("");
  const [result, setResult] = useState(false);
  const [search, setSearch] = useState("");
  const [filter, setFilter] = useState("Barchasi");
  const [docType, setDocType] = useState("Ariza");
  const [target, setTarget] = useState("Ingliz tili");
  const [appData, setAppData] = useState<AppData>({
    name: "Mubina",
    phone: "",
    drafts: [],
    online: false,
    storageError: false,
    videoAppointments: {},
  });
  const [reply, setReply] = useState<Reply>();
  const [lawResults, setLawResults] = useState<Law[]>();
  const [contractConversation, setContractConversation] = useState<{
    text: string;
    analysis: string;
  }>();
  const inContractConversation = contractConversation !== undefined;
  const [translation, setTranslation] = useState<string>();
  const [busy, setBusy] = useState(false);
  const [draftSaved, setDraftSaved] = useState(false);
  const [draftText, setDraftText] = useState("");
  const [editingDraft, setEditingDraft] = useState(false);
  const [viewedDraft, setViewedDraft] = useState<Draft>();
  const [editingProfile, setEditingProfile] = useState(false);
  const [profileName, setProfileName] = useState("");
  const [profilePhone, setProfilePhone] = useState("");
  const [notice, setNotice] = useState("");
  const [lesson, setLesson] = useState<number | null>(null);
  const [answer, setAnswer] = useState<number | null>(null);
  const [completed, setCompleted] = useState<number[]>([]);
  const [booking, setBooking] = useState<number | null>(null);
  const [booked, setBooked] = useState(false);
  const [meeting, setMeeting] = useState(false);
  const [date, setDate] = useState("");
  const [time, setTime] = useState("10:00");
  const [format, setFormat] = useState("Video uchrashuv");
  const titleRef = useRef<HTMLHeadingElement>(null);
  const bookingRef = useRef<HTMLElement>(null);
  const screen = useRef(0);
  const reportedHome = useRef(true);
  const saved = appData.drafts;
  const videoAppointment =
    booked && format === "Video uchrashuv" && booking !== null
      ? appData.videoAppointments?.[booking]
      : undefined;
  const videoLink = videoAppointment ? `https://meet.jit.si/${videoAppointment.room}` : "";
  const today = new Date();
  const minimumDate = new Date(today.getTime() - today.getTimezoneOffset() * 60000)
    .toISOString()
    .slice(0, 10);
  const initials =
    appData.name === "Mubina"
      ? "MB"
      : appData.name
          .trim()
          .split(/\s+/)
          .map((part) => Array.from(part)[0])
          .slice(0, 2)
          .join("")
          .toUpperCase();

  useEffect(() => {
    if (inApp) {
      void nativeRequest<AppData>("ready")
        .then(setAppData)
        .catch(showError)
        .finally(() => setStartupReady(true));
    }
  }, []);
  useEffect(() => {
    titleRef.current?.focus({ preventScroll: true });
    const home = page === "Asosiy" && active === null;
    if (inApp && home !== reportedHome.current) {
      reportedHome.current = home;
      void nativeRequest("route", { home }).catch(showError);
    }
  }, [page, active, inContractConversation]);
  useEffect(() => {
    if (booking !== null) bookingRef.current?.scrollIntoView({ block: "start" });
  }, [booking]);
  useEffect(() => {
    window.legalBack = back;
    return () => {
      delete window.legalBack;
    };
  }, [inContractConversation]);

  function showError(error: unknown) {
    setNotice(error instanceof Error ? error.message : "Amal bajarilmadi.");
  }

  async function runTask(task: () => Promise<void>) {
    if (busy) return;
    const current = screen.current;
    setBusy(true);
    setNotice("");
    try {
      await task();
    } catch (error) {
      if (screen.current === current) showError(error);
    } finally {
      if (screen.current === current) setBusy(false);
    }
  }

  function resetScreen() {
    screen.current++;
    setBusy(false);
    setNotice("");
    setBooking(null);
    setMeeting(false);
    setSearch("");
    setFilter("Barchasi");
    setViewedDraft(undefined);
    setEditingProfile(false);
    setContractConversation(undefined);
    window.scrollTo({ top: 0 });
  }

  function back() {
    if (inContractConversation) {
      setContractConversation(undefined);
      window.scrollTo({ top: 0 });
    } else {
      go("Asosiy");
    }
  }

  function selectAppointment(index: number) {
    const appointment = appData.videoAppointments?.[index];
    setNotice("");
    setBooking(index);
    setBooked(Boolean(appointment));
    setMeeting(false);
    setDate(appointment?.date ?? "");
    setTime(appointment?.time ?? "10:00");
    setFormat("Video uchrashuv");
    bookingRef.current?.scrollIntoView({ block: "start" });
  }

  function bookAppointment() {
    if (booking === null) return;
    if (format !== "Video uchrashuv") {
      setBooked(true);
      return;
    }
    const current = screen.current;
    void runTask(async () => {
      let appointment: VideoAppointment;
      if (inApp) {
        appointment = await nativeRequest<VideoAppointment>("createVideoMeeting", {
          lawyer: String(booking),
          date,
          time,
        });
      } else {
        const bytes = crypto.getRandomValues(new Uint8Array(16));
        const token = Array.from(bytes, (byte) => byte.toString(16).padStart(2, "0")).join("");
        appointment = { date, time, room: `legalai-${token}` };
      }
      setAppData((prev) => ({
        ...prev,
        videoAppointments: { ...prev.videoAppointments, [booking]: appointment },
      }));
      if (screen.current === current) setBooked(true);
    });
  }

  function copyVideoLink(appointment: VideoAppointment) {
    const current = screen.current;
    void runTask(async () => {
      if (inApp) await nativeRequest("copyVideoMeeting", { room: appointment.room });
      else if (navigator.clipboard) await navigator.clipboard.writeText(videoLink);
      else throw new Error("Havolani tanlab, qo‘lda nusxalang.");
      if (screen.current === current) setNotice("Taklif havolasi nusxalandi.");
    });
  }

  function go(p: string) {
    resetScreen();
    setPage(p);
    setActive(null);
  }
  function open(i: number) {
    resetScreen();
    setActive(i);
    setText("");
    setResult(false);
    setLesson(null);
    setAnswer(null);
    setBooked(false);
  }
  function download(content: string, title: string) {
    if (inApp) {
      const current = screen.current;
      void runTask(async () => {
        const exported = await nativeRequest<boolean | null>("export", { text: content, title });
        if (exported && screen.current === current) setNotice("Hujjat eksport qilindi.");
      });
      return;
    }
    const url = URL.createObjectURL(new Blob([content], { type: "text/plain;charset=utf-8" }));
    const a = document.createElement("a");
    a.href = url;
    a.download = `${title}.txt`;
    a.click();
    setTimeout(() => URL.revokeObjectURL(url), 1000);
  }

  function saveDraft() {
    const title = `${docType} — ${new Date().toLocaleTimeString("uz-UZ", { hour: "2-digit", minute: "2-digit" })}`;
    const current = screen.current;
    void runTask(async () => {
      if (inApp) {
        setAppData(await nativeRequest<AppData>("saveDraft", { title, text: draftText }));
      } else {
        setAppData((prev) => ({
          ...prev,
          drafts: [{ title, body: draftText, createdAt: new Date().toISOString() }, ...prev.drafts],
        }));
      }
      if (screen.current === current) {
        setDraftSaved(true);
        setNotice("Hujjat “Hujjatlar” bo‘limiga qo‘shildi.");
      }
    });
  }

  function deleteDraft(index: number) {
    void runTask(async () => {
      if (inApp) setAppData(await nativeRequest<AppData>("deleteDraft", { index }));
      else setAppData((prev) => ({ ...prev, drafts: prev.drafts.filter((_, i) => i !== index) }));
    });
  }

  function importContract() {
    const current = screen.current;
    void runTask(async () => {
      const imported = await nativeRequest<string | null>("import");
      if (imported !== null && screen.current === current) {
        setText(imported);
        setResult(false);
      }
    });
  }

  function submitTool() {
    const input = text.trim();
    if (!input) {
      setNotice("Matn kiriting yoki namunalardan birini tanlang.");
      return;
    }
    const current = screen.current;
    void runTask(async () => {
      setResult(false);
      if (active === 3) {
        if (input.length < 25)
          throw new Error("Kamida 25 belgidan iborat shartnoma matnini kiriting.");
        if (!inApp) throw new Error("Gemini tahlili uchun mobil ilovani oching.");
        const analysis = await nativeRequest<string>("contract", { text: input });
        if (screen.current === current) {
          setContractConversation({ text: input, analysis });
          window.scrollTo({ top: 0 });
        }
        return;
      }
      setReply(undefined);
      setLawResults(undefined);
      setTranslation(undefined);
      setDraftSaved(false);
      setEditingDraft(false);
      setDraftText(documentText);
      if (inApp && active === 0) {
        const response = await nativeRequest<Reply>("chat", { text: input });
        if (screen.current === current) setReply(response);
      } else if (inApp && active === 2) {
        const response = await nativeRequest<Law[]>("laws", { text: input });
        if (screen.current === current) setLawResults(response);
      } else if (inApp && active === 4) {
        const response = await nativeRequest<string>("translate", { target, text: input });
        if (screen.current === current) setTranslation(response);
      }
      if (screen.current === current) setResult(true);
    });
  }

  function openExternal(url: string) {
    void nativeRequest("openLink", { url }).catch(showError);
  }

  function saveProfile() {
    const current = screen.current;
    void runTask(async () => {
      setAppData(
        await nativeRequest<AppData>("updateProfile", { name: profileName, phone: profilePhone }),
      );
      if (screen.current === current) setEditingProfile(false);
    });
  }
  const documentText = `NAMUNAVIY ${docType.toUpperCase()} — DEMO\n\nKimga: [tashkilot nomi]\nKimdan: [F.I.Sh. va aloqa ma’lumotlari]\n\nMurojaat mazmuni:\n${text}\n\nYuqoridagi holatni ko‘rib chiqishingizni va yozma javob berishingizni so‘rayman.\n\nIlovalar: [tasdiqlovchi hujjatlar]\nSana: ${new Date().toLocaleDateString("uz-UZ")}\nImzo: ______________\n\nBu avtomatik AI hujjati emas, demo shablon. Yuborishdan oldin mutaxassisga tekshirtiring.`;
  const shownTools = tools
    .map((t, i) => ({ ...t, i }))
    .filter((t) => `${t.title} ${t.name} ${t.desc}`.toLowerCase().includes(search.toLowerCase()));
  const lawyerView = (page === "Advokatlar" && active === null) || active === 6;
  const educationView = active === 5;
  const visibleLaws =
    lawResults ??
    laws
      .filter(
        (l) =>
          `${l.title} ${l.desc} ${l.query}`.toLowerCase().includes(text.toLowerCase()) ||
          l.category.toLowerCase().includes(text.toLowerCase()),
      )
      .map((law) => ({
        ...law,
        url: `https://lex.uz/uz/search/all?query=${encodeURIComponent(law.title)}`,
      }));
  const nav = [
    { title: "Asosiy", icon: "grid" },
    { title: "Advokatlar", icon: "people" },
    { title: "Hujjatlar", icon: "file" },
    { title: "Profil", icon: "user" },
  ];
  return (
    <div className="min-h-screen bg-[#F8FBF8] text-[#234D3C]">
      <Startup ready={startupReady} Sculpture={Sculpture} />
      <header className="border-b border-[#234D3C]/10 bg-[#F8FBF8]">
        <div className="mx-auto flex max-w-[1280px] flex-wrap items-center justify-between gap-4 px-6 py-5 md:px-10">
          <button
            onClick={() => go("Asosiy")}
            className="flex min-h-11 items-center gap-3"
            aria-label="LEGAL AI — bosh sahifa"
          >
            <span className="flex h-10 w-10 items-center justify-center rounded-xl bg-[#DDEEE3]">
              <svg width="23" height="26" viewBox="0 0 32 36" aria-hidden="true">
                <path d="m5 26 2-17 15-6-4 17-13 6Z" fill="#8DBBA0" />
                <path d="m11 32 3-17 14-8-2 17-15 8Z" fill="#234D3C" />
              </svg>
            </span>
            <span className="text-lg font-bold tracking-[.06em]">LEGAL AI</span>
          </button>
          <div className="flex items-center gap-4">
            <span className="rounded-md border border-[#234D3C]/20 px-2 py-1 text-xs font-medium tracking-wider">
              DEMO
            </span>
            <button
              onClick={() => go("Profil")}
              className="flex h-11 w-11 items-center justify-center rounded-full bg-[#DDEEE3] text-sm font-semibold"
              aria-label="Profilni ochish"
            >
              {initials}
            </button>
          </div>
        </div>
      </header>
      <nav
        aria-label="Asosiy navigatsiya"
        className="fixed inset-x-0 bottom-0 z-40 border-t border-[#234D3C]/10 bg-[#F8FBF8]/95 px-2 pt-2 pb-[max(0.5rem,env(safe-area-inset-bottom))] backdrop-blur-xl"
      >
        <div className="mx-auto grid max-w-xl grid-cols-4 gap-1">
          {nav.map((n) => {
            const selected =
              active !== null
                ? active === 6
                  ? n.title === "Advokatlar"
                  : active === 1 || active === 3
                    ? n.title === "Hujjatlar"
                    : n.title === "Asosiy"
                : page === n.title;
            return (
              <button
                key={n.title}
                onClick={() => go(n.title)}
                aria-current={selected ? "page" : undefined}
                className={`flex min-h-16 min-w-0 flex-col items-center justify-center gap-1 rounded-2xl px-1 py-2 text-sm transition-colors ${selected ? "bg-[#DDEEE3] font-semibold text-[#234D3C]" : "text-[#53695b] hover:bg-[#edf3ed]"}`}
              >
                <Glyph name={n.icon} size={22} />
                <span>{n.title}</span>
              </button>
            );
          })}
        </div>
      </nav>
      <main className="mx-auto max-w-[1280px] px-6 pb-[calc(7rem+env(safe-area-inset-bottom))] pt-9 md:px-10 md:pt-12">
        {active === null && page === "Asosiy" ? (
          <>
            <div className="mb-8 flex items-end justify-between gap-4">
              <div>
                <p className="mb-3 text-sm text-[#53695b]">
                  Assalomu alaykum! Sizga yordam berishga tayyormiz.
                </p>
                <h1
                  ref={titleRef}
                  tabIndex={-1}
                  className="text-4xl font-semibold leading-[1.14] tracking-[-.045em] md:text-[52px]"
                >
                  Huquqingizni
                  <br className="sm:hidden" /> kashf eting.
                </h1>
              </div>
              <span className="hidden items-center gap-2 pb-2 text-sm text-[#53695b] sm:flex">
                <span className="h-2 w-2 rounded-full bg-[#608e70]" />
                Siz uchun. Har doim.
              </span>
            </div>
            <section className="grid grid-cols-[minmax(0,.9fr)_minmax(0,1.1fr)] items-center gap-3 overflow-hidden rounded-[24px] bg-[#DDEEE3] px-3 py-5 sm:gap-6 sm:px-8 md:px-12">
              <div className="relative mx-auto h-[174px] w-full max-w-[300px] sm:h-[220px]">
                <Sculpture hero paused={paused} />
                <button
                  onClick={() => setPaused(!paused)}
                  aria-pressed={paused}
                  aria-label={paused ? "Animatsiyani davom ettirish" : "Animatsiyani to‘xtatish"}
                  className="absolute -bottom-1 left-0 flex min-h-11 min-w-11 items-center justify-center rounded-full border border-[#234D3C]/20 text-sm"
                >
                  {paused ? "▷" : "Ⅱ"}
                </button>
              </div>
              <div className="min-w-0 py-2">
                <h2 className="text-2xl font-semibold leading-tight tracking-[-.04em] sm:text-4xl">
                  AI yordamchi
                </h2>
                <p className="mt-2 max-w-xs text-sm leading-6 text-[#476451]">
                  Huquqiy savollarga sodda javob.
                </p>
                <button
                  onClick={() => open(0)}
                  className={`${primary} mt-4 rounded-full px-4 sm:px-6`}
                >
                  Boshlash <Glyph name="arrow" size={18} />
                </button>
                <p className="mt-2 text-xs text-[#476451]">
                  {appData.online ? "AI xizmati" : "Demo rejimi"}
                </p>
              </div>
            </section>
            <section className="mt-9">
              <div className="mb-5 flex flex-wrap items-center justify-between gap-4">
                <div>
                  <h2 className="text-2xl font-semibold tracking-[-.035em]">
                    Qanday yordam kerak?
                  </h2>
                  <p className="mt-1 text-sm text-[#53695b]">
                    Huquqiy masalangiz uchun kerakli vositani tanlang.
                  </p>
                </div>
                <label className="flex min-h-12 items-center gap-3 rounded-xl border border-[#234D3C]/15 bg-white px-4">
                  <Glyph name="search" size={18} />
                  <input
                    value={search}
                    onChange={(e) => setSearch(e.target.value)}
                    aria-label="Xizmatlarni qidirish"
                    placeholder="Xizmat qidirish…"
                    className="w-48 bg-transparent text-sm outline-offset-4"
                  />
                </label>
              </div>
              <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
                {shownTools.map((t) => (
                  <button
                    key={t.i}
                    onClick={() => open(t.i)}
                    className={`group flex min-h-[142px] items-center gap-4 rounded-2xl border border-[#234D3C]/[.06] p-5 text-left transition-colors hover:bg-[#dce9de] ${t.i % 2 ? "bg-[#eff2e8]" : "bg-[#e8f0e9]"}`}
                  >
                    <span className="flex h-12 w-12 shrink-0 items-center justify-center rounded-2xl bg-[#d1e4d6] text-[#345e46]">
                      <Glyph name={t.icon} size={24} />
                    </span>
                    <span className="flex-1">
                      <span className="block text-base font-semibold">{t.title}</span>
                      <span className="mt-1 block text-sm leading-6 text-[#53695b]">{t.desc}</span>
                    </span>
                    <Glyph name="arrow" size={18} />
                  </button>
                ))}
              </div>
              {shownTools.length === 0 && (
                <p className="rounded-xl bg-[#edf3ed] p-6 text-sm">
                  Xizmat topilmadi. Boshqa so‘z bilan qidirib ko‘ring.
                </p>
              )}
            </section>
            <section className="mt-7 flex flex-wrap items-center justify-between gap-5 rounded-2xl bg-[#234D3C] px-7 py-6 text-[#F8FBF8]">
              <div className="flex items-center gap-4">
                <Glyph name="shield" size={30} />
                <div>
                  <h2 className="text-lg font-medium">Huquqingizni bilish — kuchdir.</h2>
                  <p className="mt-1 text-sm text-[#DDEEE3]">
                    Har bir inson uchun qulay va tushunarli huquqiy yordam.
                  </p>
                </div>
              </div>
              <button
                onClick={() => open(5)}
                className="flex min-h-11 items-center gap-3 rounded-xl bg-[#DDEEE3] px-5 text-sm font-medium text-[#234D3C]"
              >
                O‘rganishni boshlash <Glyph name="arrow" size={18} />
              </button>
            </section>
          </>
        ) : (
          <>
            <button
              onClick={back}
              className={`${inContractConversation ? "mb-4" : "mb-6"} flex min-h-11 items-center gap-2 text-sm`}
            >
              <Glyph name="back" size={18} />
              {inContractConversation ? "Shartnomaga qaytish" : "Bosh sahifaga"}
            </button>
            <div
              className={`${inContractConversation ? "mb-5" : "mb-8"} flex items-center justify-between gap-4`}
            >
              <div>
                <p className="mb-2 text-xs tracking-[.16em] text-[#53695b]">
                  {active === 3 ? "LEGAL AI · GEMINI" : "LEGAL AI · DEMO MAYDONI"}
                </p>
                <h1
                  ref={titleRef}
                  tabIndex={-1}
                  className={`${inContractConversation ? "text-3xl" : "text-4xl"} font-semibold tracking-[-.04em]`}
                >
                  {inContractConversation
                    ? "Shartnoma bo‘yicha suhbat"
                    : active !== null
                      ? tools[active].title
                      : page}
                </h1>
                {!inContractConversation && (
                  <p className="mt-3 max-w-2xl text-sm leading-6 text-[#53695b]">
                    {active !== null
                      ? tools[active].desc
                      : page === "Advokatlar"
                        ? "Namunaviy mutaxassislar bilan tanishing va uchrashuv jarayonini sinab ko‘ring."
                        : page === "Hujjatlar"
                          ? inApp
                            ? "Tayyorlangan va qurilmaga saqlangan hujjatlaringiz."
                            : "Shu sessiyada tayyorlangan hujjatlaringiz."
                          : "Shaxsiy kabinetingiz."}
                  </p>
                )}
              </div>
              {active !== null && !inContractConversation && (
                <div className="hidden h-36 w-44 shrink-0 sm:block">
                  <Sculpture variant={active} paused={paused} />
                </div>
              )}
            </div>
            {contractConversation ? (
              <ContractConversation
                document={contractConversation.text}
                analysis={contractConversation.analysis}
              />
            ) : lawyerView ? (
              <section>
                <div className="mb-6 flex flex-wrap gap-2">
                  {["Barchasi", ...lawyers.map((l) => l.field)].map((f) => (
                    <button
                      key={f}
                      disabled={busy}
                      onClick={() => {
                        setFilter(f);
                        setBooking(null);
                        setMeeting(false);
                      }}
                      aria-pressed={filter === f}
                      className={`${secondary} ${filter === f ? "bg-[#234D3C] text-white hover:bg-[#234D3C]" : ""}`}
                    >
                      {f}
                    </button>
                  ))}
                </div>
                <div className="grid gap-4 lg:grid-cols-3">
                  {lawyers
                    .map((l, i) => ({ ...l, i }))
                    .filter((l) => filter === "Barchasi" || filter === l.field)
                    .map((l) => (
                      <article
                        key={l.name}
                        className="rounded-2xl border border-[#234D3C]/10 bg-white p-6"
                      >
                        <div className="flex items-center gap-4">
                          <span className="flex h-16 w-16 shrink-0 items-center justify-center rounded-2xl bg-[#DDEEE3] text-xl">
                            {l.initials}
                          </span>
                          <div>
                            <h2 className="font-semibold">{l.name}</h2>
                            <p className="mt-1 text-sm text-[#53695b]">{l.field}</p>
                          </div>
                        </div>
                        <p className="mt-5 text-sm">
                          ★ {l.rating}{" "}
                          <span className="text-[#53695b]">({l.reviews} ta namunaviy baho)</span>
                        </p>
                        <p className="mt-2 text-sm text-[#53695b]">
                          {l.years} yillik tajriba · Namuna profil
                        </p>
                        <div className="my-5 border-t border-[#234D3C]/10 pt-4">
                          <span className="text-xl font-semibold">{l.price}</span>
                          <span className="text-sm"> so‘m / maslahat</span>
                        </div>
                        <button
                          onClick={() => selectAppointment(l.i)}
                          disabled={busy}
                          className={`${primary} w-full`}
                        >
                          {appData.videoAppointments?.[l.i]
                            ? "Uchrashuvni ko‘rish"
                            : "Uchrashuv tanlash"}{" "}
                          <Glyph name="arrow" size={18} />
                        </button>
                      </article>
                    ))}
                </div>
                {inApp && (
                  <button
                    onClick={() => openExternal("https://gov.uz/oz/advice/722/document/1272")}
                    className={`${secondary} mt-5`}
                  >
                    Advokatlarning rasmiy reyestri <Glyph name="arrow" size={16} />
                  </button>
                )}
                {booking === null && notice && (
                  <p role="status" className="mt-4 text-sm">
                    {notice}
                  </p>
                )}
                {booking !== null && (
                  <section
                    ref={bookingRef}
                    className="mt-6 rounded-2xl bg-[#e8f0e9] p-6"
                    aria-label="Uchrashuvni belgilash"
                  >
                    <h2 className="text-xl font-semibold">
                      {lawyers[booking].name} bilan uchrashuv
                    </h2>
                    <p className="mt-2 text-sm">
                      {format === "Video uchrashuv"
                        ? "Bu namunaviy profil. Uchrashuv havolasini suhbatdoshingizga o‘zingiz yuboring."
                        : "Onlayn yozishma demo rejimida ishlaydi."}
                    </p>
                    {!booked ? (
                      <form
                        onSubmit={(e) => {
                          e.preventDefault();
                          bookAppointment();
                        }}
                        className="mt-5 grid gap-4 sm:grid-cols-3"
                      >
                        <label className="text-sm">
                          Sana
                          <input
                            required
                            type="date"
                            min={minimumDate}
                            value={date}
                            disabled={busy}
                            onChange={(e) => setDate(e.target.value)}
                            className={field}
                          />
                        </label>
                        <label className="text-sm">
                          Vaqt
                          <select
                            value={time}
                            disabled={busy}
                            onChange={(e) => setTime(e.target.value)}
                            className={field}
                          >
                            {["10:00", "11:30", "14:00", "16:00"].map((t) => (
                              <option key={t}>{t}</option>
                            ))}
                          </select>
                        </label>
                        <label className="text-sm">
                          Format
                          <select
                            value={format}
                            disabled={busy}
                            onChange={(e) => setFormat(e.target.value)}
                            className={field}
                          >
                            <option>Video uchrashuv</option>
                            <option>Onlayn yozishma</option>
                          </select>
                        </label>
                        <button disabled={busy} className={primary}>
                          {busy
                            ? "Iltimos, kuting…"
                            : format === "Video uchrashuv"
                              ? "Video uchrashuv yaratish"
                              : "Demo uchrashuvni belgilash"}
                        </button>
                      </form>
                    ) : videoAppointment ? (
                      <div className="mt-5">
                        <p className="mb-4 flex items-center gap-2 text-sm">
                          <Glyph name="check" />
                          Video uchrashuv · {videoAppointment.date}, {videoAppointment.time}
                        </p>
                        <label className="block text-sm">
                          Taklif havolasi
                          <input
                            className={field}
                            readOnly
                            value={videoLink}
                            onFocus={(event) => event.currentTarget.select()}
                          />
                        </label>
                        <div className="mt-4 flex flex-wrap gap-3">
                          <a
                            href={videoLink}
                            target="_blank"
                            rel="noreferrer"
                            className={primary}
                            onClick={(event) => {
                              if (!inApp) return;
                              event.preventDefault();
                              void runTask(async () => {
                                await nativeRequest("openVideoMeeting", {
                                  room: videoAppointment.room,
                                });
                              });
                            }}
                          >
                            <Glyph name="video" size={18} /> Video qo‘ng‘iroqqa qo‘shilish
                          </a>
                          <button
                            className={secondary}
                            disabled={busy}
                            onClick={() => copyVideoLink(videoAppointment)}
                          >
                            Havolani nusxalash
                          </button>
                          <button
                            className={secondary}
                            disabled={busy}
                            onClick={() => {
                              setNotice("");
                              setBooked(false);
                            }}
                          >
                            Yangi uchrashuv
                          </button>
                        </div>
                      </div>
                    ) : (
                      <div className="mt-5">
                        <p role="status" className="mb-4 flex items-center gap-2 text-sm">
                          <Glyph name="check" />
                          Demo uchrashuv belgilandi: {date}, {time} · {format}
                        </p>
                        <button onClick={() => setMeeting(true)} className={primary}>
                          Yozishma demosini ochish
                        </button>
                      </div>
                    )}
                    {meeting && (
                      <div className="mt-5 rounded-2xl bg-[#234D3C] p-8 text-center text-white">
                        <span className="mx-auto flex h-24 w-24 items-center justify-center rounded-2xl bg-[#DDEEE3] text-3xl text-[#234D3C]">
                          {lawyers[booking].initials}
                        </span>
                        <h3 className="mt-4 text-xl">{lawyers[booking].name}</h3>
                        <p className="my-4 text-sm text-[#DDEEE3]">Onlayn yozishma demosi.</p>
                        <div className="flex flex-wrap justify-center gap-3">
                          <button
                            onClick={() => setMeeting(false)}
                            className="min-h-12 rounded-xl bg-[#F8FBF8] px-5 text-sm text-[#234D3C]"
                          >
                            Uchrashuvni tugatish
                          </button>
                        </div>
                      </div>
                    )}
                    {notice && (
                      <p role="status" className="mt-4 text-sm">
                        {notice}
                      </p>
                    )}
                  </section>
                )}
              </section>
            ) : educationView ? (
              <section className="grid gap-6 md:grid-cols-[1fr_1.5fr]">
                <div className="space-y-3">
                  {lessons.map((l, i) => (
                    <button
                      key={l.title}
                      onClick={() => {
                        setLesson(i);
                        setAnswer(null);
                      }}
                      className={`flex min-h-24 w-full items-center justify-between gap-4 rounded-2xl border border-[#234D3C]/10 p-5 text-left ${lesson === i ? "bg-[#DDEEE3]" : "bg-white"}`}
                    >
                      <span>
                        <span className="block font-medium">{l.title}</span>
                        <span className="mt-1 block text-sm text-[#53695b]">
                          {l.length} · Qisqa dars
                        </span>
                      </span>
                      {completed.includes(i) ? <Glyph name="check" /> : <Glyph name="arrow" />}
                    </button>
                  ))}
                  <p className="p-2 text-sm">
                    {completed.length} / {lessons.length} dars yakunlandi · Faqat joriy sessiyada
                  </p>
                </div>
                <div className="rounded-2xl bg-[#e8f0e9] p-7">
                  {lesson === null ? (
                    <>
                      <Glyph name="book" size={36} />
                      <h2 className="mt-5 text-2xl font-semibold">
                        Bilim — ishonchning boshlanishi.
                      </h2>
                      <p className="mt-3 text-sm leading-7">
                        Chapdagi mavzulardan birini tanlang, qisqa darsni o‘qing va bilimingizni
                        tekshiring.
                      </p>
                    </>
                  ) : (
                    <>
                      <h2 className="text-2xl font-semibold">{lessons[lesson].title}</h2>
                      <p className="mt-5 text-base leading-8">{lessons[lesson].body}</p>
                      <h3 className="mt-7 font-semibold">{lessons[lesson].question}</h3>
                      <div className="mt-3 space-y-2">
                        {lessons[lesson].options.map((o, i) => (
                          <button
                            key={o}
                            onClick={() => {
                              setAnswer(i);
                              if (i === lessons[lesson].answer)
                                setCompleted((prev) => [...new Set([...prev, lesson])]);
                            }}
                            aria-pressed={answer === i}
                            className={`min-h-12 w-full rounded-xl border border-[#234D3C]/20 p-3 text-left text-sm ${answer === i ? "bg-[#C5D9CB]" : "bg-white"}`}
                          >
                            {o}
                          </button>
                        ))}
                      </div>
                      {answer !== null && (
                        <p role="status" className="mt-4 text-sm">
                          {answer === lessons[lesson].answer
                            ? "To‘g‘ri! Dars yakunlandi."
                            : "Yana bir bor o‘ylab ko‘ring. Javob dars matnida bor."}
                        </p>
                      )}
                    </>
                  )}
                </div>
              </section>
            ) : active !== null ? (
              <section className="grid gap-6 lg:grid-cols-[1fr_1fr]">
                <form
                  onSubmit={(e) => {
                    e.preventDefault();
                    submitTool();
                  }}
                  className="rounded-2xl border border-[#234D3C]/10 bg-white p-6 md:p-8"
                >
                  {active === 1 && (
                    <label className="mb-5 block text-sm">
                      Hujjat turi
                      <select
                        value={docType}
                        disabled={busy}
                        onChange={(e) => {
                          setDocType(e.target.value);
                          setResult(false);
                        }}
                        className={field}
                      >
                        <option>Ariza</option>
                        <option>Shikoyat</option>
                      </select>
                    </label>
                  )}
                  {active === 4 && (
                    <label className="mb-5 block text-sm">
                      Tarjima tili
                      <select
                        value={target}
                        disabled={busy}
                        onChange={(e) => {
                          setTarget(e.target.value);
                          setResult(false);
                        }}
                        className={field}
                      >
                        <option>Ingliz tili</option>
                        <option>Rus tili</option>
                      </select>
                    </label>
                  )}
                  <label htmlFor="demo-text" className="text-sm font-medium">
                    {tools[active].label}
                  </label>
                  <textarea
                    id="demo-text"
                    required
                    disabled={busy}
                    maxLength={active === 3 ? 30000 : active === 4 ? 8000 : 2000}
                    value={text}
                    onChange={(e) => {
                      setText(e.target.value);
                      setResult(false);
                    }}
                    rows={7}
                    className={`${field} resize-y leading-7`}
                    placeholder={tools[active].placeholder}
                  />
                  <div className="my-4 flex flex-wrap gap-2">
                    {(active === 0
                      ? ["Ish haqim kechikmoqda", "Tovarni qaytarish", "Ijara shartnomasi"]
                      : active === 2
                        ? ["Mehnat", "Oila", "Shartnoma"]
                        : active === 4
                          ? ["Tomonlar shartnoma shartlarini bajarish majburiyatini oladi."]
                          : active === 3
                            ? [
                                "To‘lov 10 kun ichida amalga oshiriladi. Yetkazib berish muddati kelishiladi.",
                              ]
                            : ["Ish haqining kechikishi yuzasidan ish beruvchiga murojaat."]
                    ).map((s) => (
                      <button
                        key={s}
                        type="button"
                        disabled={busy}
                        onClick={() => {
                          setText(s);
                          setResult(false);
                        }}
                        className="min-h-11 rounded-lg bg-[#edf3ed] px-3 py-2 text-left text-sm"
                      >
                        {s}
                      </button>
                    ))}
                  </div>
                  {inApp && active === 3 && (
                    <button
                      type="button"
                      onClick={importContract}
                      disabled={busy}
                      className={`${secondary} mb-3`}
                    >
                      <Glyph name="file" size={18} /> Fayldan matn olish
                    </button>
                  )}
                  <button disabled={busy} className={`${primary} w-full disabled:opacity-60`}>
                    {busy
                      ? active === 3
                        ? "Gemini tahlil qilmoqda…"
                        : "Iltimos, kuting…"
                      : active === 4 && appData.online
                        ? "Tarjima qilish"
                        : tools[active].action}
                    <Glyph name="arrow" size={18} />
                  </button>
                  <p className="mt-4 text-xs leading-5 text-[#53695b]">
                    {active === 3
                      ? "Shartnoma va savollaringiz tahlil uchun Gemini’ga yuboriladi."
                      : appData.online && (active === 0 || active === 4)
                        ? "Matn AI xizmatiga yuboriladi. Maxfiy ma’lumot kiritmang."
                        : "Demo rejimi. Maxfiy ma’lumot kiritmang. Matn serverga yuborilmaydi."}
                  </p>
                  {!result && notice && (
                    <p role="status" className="mt-4 text-sm leading-6">
                      {notice}
                    </p>
                  )}
                </form>
                <div className="rounded-2xl bg-[#e8f0e9] p-6 md:p-8" aria-live="polite">
                  {!result ? (
                    <div className="flex h-full min-h-80 flex-col items-center justify-center text-center">
                      <div className="h-44 w-56 max-w-full">
                        <Sculpture variant={active} paused={paused} />
                      </div>
                      <h2 className="text-xl font-medium">Aniqlik sari birinchi qadam.</h2>
                      <p className="mt-3 max-w-xs text-sm leading-6 text-[#53695b]">
                        {active === 3
                          ? "Tahlil tayyor bo‘lganda Gemini bilan suhbat sahifasi ochiladi."
                          : "Matn kiriting yoki namunalardan birini tanlang. Natija shu yerda ko‘rinadi."}
                      </p>
                    </div>
                  ) : (
                    <>
                      <span className="mb-4 inline-block rounded-md border border-[#234D3C]/20 px-2 py-1 text-xs font-medium">
                        {appData.online && (active === 0 || active === 4)
                          ? "AI NATIJASI"
                          : "NAMUNAVIY NATIJA · AI EMAS"}
                      </span>
                      {active === 0 && (
                        <>
                          <h2 className="text-xl font-semibold">
                            Masalangizga bosqichma-bosqich yondashuv
                          </h2>
                          <p className="my-4 break-words text-sm leading-6">
                            Sizning savolingiz: “{text}”
                          </p>
                          {reply ? (
                            <>
                              <p className="my-4 whitespace-pre-wrap break-words text-sm leading-6">
                                {reply.text}
                              </p>
                              {reply.sources.map((source) => (
                                <button
                                  key={source.url}
                                  onClick={() => openExternal(source.url)}
                                  className={secondary}
                                >
                                  {source.title} <Glyph name="arrow" size={16} />
                                </button>
                              ))}
                            </>
                          ) : (
                            [
                              "Holatni aniqlashtiring: voqea sanasi, tomonlar va yozma kelishuvlarni qayd eting.",
                              "Dalillarni yig‘ing: shartnoma, chek, to‘lov ma’lumotlari va yozishmalarni saqlang.",
                              "Tegishli qonunchilikni rasmiy manbada tekshiring; aniq yechim vaziyatga bog‘liq.",
                              "Yozma murojaat tayyorlang. Zarur bo‘lsa, malakali advokat bilan maslahatlashing.",
                            ].map((s, i) => (
                              <div key={s} className="mt-4 flex gap-3 text-sm leading-6">
                                <span className="flex h-7 w-7 shrink-0 items-center justify-center rounded-lg bg-[#C5D9CB]">
                                  {i + 1}
                                </span>
                                {s}
                              </div>
                            ))
                          )}
                          <div className="mt-6 flex flex-wrap gap-2">
                            <button onClick={() => open(2)} className={secondary}>
                              Qonunlarni topish
                            </button>
                            <button onClick={() => open(6)} className={secondary}>
                              Advokat topish
                            </button>
                          </div>
                        </>
                      )}
                      {active === 1 && (
                        <>
                          <h2 className="mb-4 text-xl font-semibold">{docType} loyihasi</h2>
                          {editingDraft ? (
                            <textarea
                              aria-label="Hujjat matni"
                              rows={10}
                              maxLength={5000}
                              value={draftText}
                              onChange={(event) => {
                                setDraftText(event.target.value);
                                setDraftSaved(false);
                              }}
                              className={`${field} resize-y leading-7`}
                            />
                          ) : (
                            <pre className="whitespace-pre-wrap break-words rounded-xl bg-white p-5 font-sans text-sm leading-7">
                              {draftText}
                            </pre>
                          )}
                          <div className="mt-5 flex flex-wrap gap-3">
                            <button
                              onClick={() => download(draftText, docType)}
                              disabled={busy || !draftText.trim()}
                              className={secondary}
                            >
                              <Glyph name="download" size={18} />
                              TXT yuklash
                            </button>
                            {inApp && (
                              <button
                                disabled={busy}
                                onClick={() => setEditingDraft(!editingDraft)}
                                className={secondary}
                              >
                                {editingDraft ? "Ko‘rib chiqish" : "Tahrirlash"}
                              </button>
                            )}
                            <button
                              onClick={saveDraft}
                              disabled={busy || draftSaved || !draftText.trim()}
                              className={`${primary} disabled:opacity-60`}
                            >
                              {draftSaved
                                ? "Saqlandi"
                                : inApp
                                  ? "Qurilmaga saqlash"
                                  : "Sessiyaga saqlash"}
                            </button>
                          </div>
                        </>
                      )}
                      {active === 2 && (
                        <>
                          <h2 className="text-xl font-semibold">Mavzu bo‘yicha ma’lumotlar</h2>
                          <p className="my-3 text-sm text-[#53695b]">
                            Bu mahalliy namuna katalogi. Amaldagi tahrirni LexUZ orqali tekshiring.
                          </p>
                          {visibleLaws.length ? (
                            visibleLaws.map((l) => (
                              <article key={l.title} className="mt-3 rounded-xl bg-white p-5">
                                <span className="text-xs text-[#53695b]">{l.category}</span>
                                <h3 className="mt-2 font-semibold">{l.title}</h3>
                                <p className="mt-2 text-sm leading-6">{l.desc}</p>
                                <a
                                  href={l.url}
                                  onClick={(event) => {
                                    if (inApp) {
                                      event.preventDefault();
                                      openExternal(l.url);
                                    }
                                  }}
                                  target="_blank"
                                  rel="noreferrer"
                                  className="mt-3 inline-flex min-h-11 items-center gap-2 text-sm underline underline-offset-4"
                                >
                                  LexUZ’da tekshirish <Glyph name="arrow" size={16} />
                                </a>
                              </article>
                            ))
                          ) : (
                            <p className="mt-5 rounded-xl bg-white p-5 text-sm">
                              Namuna katalogida mos natija yo‘q. Mehnat, oila yoki shartnoma
                              bo‘yicha qidirib ko‘ring.
                            </p>
                          )}
                        </>
                      )}
                      {active === 4 && (
                        <>
                          <h2 className="text-xl font-semibold">
                            {target} — {appData.online ? "tarjima" : "namuna tarjima"}
                          </h2>
                          {translation ? (
                            <p className="mt-5 whitespace-pre-wrap break-words rounded-xl bg-white p-5 text-base leading-8">
                              {translation}
                            </p>
                          ) : text.trim() ===
                            "Tomonlar shartnoma shartlarini bajarish majburiyatini oladi." ? (
                            <p className="mt-5 rounded-xl bg-white p-5 text-base leading-8">
                              {target === "Ingliz tili"
                                ? "The parties undertake to fulfill the terms of the agreement."
                                : "Стороны обязуются выполнять условия договора."}
                            </p>
                          ) : (
                            <p className="mt-5 rounded-xl bg-white p-5 text-sm leading-7">
                              Erkin matn tarjimasi demo rejimida ulanmagan. “Tomonlar shartnoma
                              shartlarini bajarish majburiyatini oladi.” namunasini tanlab, ikki
                              tildagi tarjimani sinab ko‘ring.
                            </p>
                          )}
                          <p className="mt-4 text-sm leading-6">
                            Yuridik hujjatni ishlatishdan oldin tarjimani malakali mutaxassisga
                            tekshirtiring.
                          </p>
                        </>
                      )}
                      {notice && (
                        <p role="status" className="mt-4 text-sm leading-6">
                          {notice}
                        </p>
                      )}
                    </>
                  )}
                </div>
              </section>
            ) : page === "Hujjatlar" ? (
              <section>
                <div className="mb-6 flex flex-wrap gap-3">
                  <button onClick={() => open(1)} className={primary}>
                    Yangi hujjat <Glyph name="file" size={18} />
                  </button>
                  <button onClick={() => open(3)} className={secondary}>
                    Shartnoma tahlili
                  </button>
                </div>
                {saved.length === 0 ? (
                  <div className="rounded-2xl bg-[#e8f0e9] p-12 text-center">
                    <span className="mx-auto flex w-fit">
                      <Glyph name="file" size={42} />
                    </span>
                    <h2 className="mt-5 text-xl font-medium">Hali hujjatlar yo‘q</h2>
                    <p className="mt-3 text-sm text-[#53695b]">
                      {inApp
                        ? "Ariza yoki shikoyat tayyorlang va uni qurilmangizga saqlang."
                        : "Ariza yoki shikoyat tayyorlang va uni shu sessiyaga saqlang."}
                    </p>
                  </div>
                ) : (
                  <div className="space-y-3">
                    {saved.map((d, i) => (
                      <article
                        key={`${d.title}-${i}`}
                        className="flex flex-wrap items-center justify-between gap-4 rounded-2xl border border-[#234D3C]/10 bg-white p-5"
                      >
                        <div className="flex items-center gap-4">
                          <Glyph name="file" />
                          <div>
                            <h2 className="font-medium">
                              <button
                                className="text-left"
                                onClick={() => setViewedDraft(viewedDraft === d ? undefined : d)}
                                aria-expanded={viewedDraft === d}
                              >
                                {d.title}
                              </button>
                            </h2>
                            <p className="mt-1 text-sm text-[#53695b]">Demo loyiha · TXT</p>
                          </div>
                        </div>
                        <div className="flex gap-2">
                          <button
                            onClick={() => download(d.body, d.title)}
                            disabled={busy}
                            className={secondary}
                          >
                            <Glyph name="download" size={18} />
                            Yuklash
                          </button>
                          <button
                            onClick={() => deleteDraft(i)}
                            disabled={busy}
                            className={secondary}
                            aria-label={`${d.title} hujjatini o‘chirish`}
                          >
                            <Glyph name="close" size={18} />
                          </button>
                        </div>
                        {viewedDraft === d && (
                          <pre className="w-full whitespace-pre-wrap break-words rounded-xl bg-[#e8f0e9] p-5 font-sans text-sm leading-7">
                            {d.body}
                          </pre>
                        )}
                      </article>
                    ))}
                  </div>
                )}
                {notice && (
                  <p role="status" className="mt-4 text-sm">
                    {notice}
                  </p>
                )}
              </section>
            ) : (
              <section className="grid gap-6 md:grid-cols-[1fr_1.5fr]">
                <div className="rounded-2xl bg-[#DDEEE3] p-8">
                  <span className="flex h-20 w-20 items-center justify-center rounded-2xl bg-[#C5D9CB] text-2xl">
                    {initials}
                  </span>
                  <h2 className="mt-5 break-words text-2xl font-semibold">{appData.name}</h2>
                  <p className="mt-2 text-sm">
                    {appData.phone ||
                      (inApp ? "Qurilmadagi profil" : "Namuna foydalanuvchi · Demo akkaunt")}
                  </p>
                  {inApp ? (
                    editingProfile ? (
                      <form
                        className="mt-5 space-y-3"
                        onSubmit={(event) => {
                          event.preventDefault();
                          saveProfile();
                        }}
                      >
                        <label className="block text-sm">
                          Ism
                          <input
                            className={field}
                            required
                            maxLength={80}
                            value={profileName}
                            onChange={(event) => setProfileName(event.target.value)}
                          />
                        </label>
                        <label className="block text-sm">
                          Telefon
                          <input
                            className={field}
                            type="tel"
                            maxLength={32}
                            value={profilePhone}
                            onChange={(event) => setProfilePhone(event.target.value)}
                          />
                        </label>
                        <div className="flex flex-wrap gap-2">
                          <button className={primary} disabled={busy}>
                            Saqlash
                          </button>
                          <button
                            type="button"
                            className={secondary}
                            disabled={busy}
                            onClick={() => setEditingProfile(false)}
                          >
                            Bekor qilish
                          </button>
                        </div>
                      </form>
                    ) : (
                      <button
                        className={`${secondary} mt-5`}
                        onClick={() => {
                          setProfileName(appData.name);
                          setProfilePhone(appData.phone);
                          setEditingProfile(true);
                        }}
                      >
                        Profilni tahrirlash
                      </button>
                    )
                  ) : (
                    <p className="mt-6 text-sm leading-7">
                      Ma’lumotlar joriy sahifa sessiyasida turadi.
                    </p>
                  )}
                  {notice && (
                    <p role="status" className="mt-4 text-sm">
                      {notice}
                    </p>
                  )}
                </div>
                <div className="space-y-3">
                  {[
                    {
                      title: "Saqlangan hujjatlar",
                      value: `${saved.length} ta`,
                      action: () => go("Hujjatlar"),
                      icon: "file",
                    },
                    {
                      title: "Huquqiy ta’lim",
                      value: `${completed.length} / 3 dars`,
                      action: () => open(5),
                      icon: "book",
                    },
                    {
                      title: "Advokat bilan maslahat",
                      value: "Demo uchrashuv",
                      action: () => go("Advokatlar"),
                      icon: "people",
                    },
                  ].map((item) => (
                    <button
                      key={item.title}
                      onClick={item.action}
                      className="flex min-h-24 w-full items-center gap-4 rounded-2xl border border-[#234D3C]/10 bg-white p-5 text-left"
                    >
                      <Glyph name={item.icon} />
                      <span className="flex-1">
                        <span className="block font-medium">{item.title}</span>
                        <span className="mt-1 block text-sm text-[#53695b]">{item.value}</span>
                      </span>
                      <Glyph name="arrow" size={18} />
                    </button>
                  ))}
                </div>
              </section>
            )}
          </>
        )}
        <footer className="mt-12 flex flex-wrap justify-between gap-3 border-t border-[#234D3C]/10 pt-6 text-xs leading-6 text-[#53695b]">
          <span>LEGAL AI — Huquqingiz. Himoyangiz. Kelajagingiz.</span>
          <span>
            {active === 3
              ? "Gemini · Shartnoma tahlili"
              : inApp
                ? "Demo · Umumiy huquqiy ma’lumot"
                : "Demo · Haqiqiy yuridik maslahat emas · Ma’lumotlar saqlanmaydi"}
          </span>
        </footer>
        {appData.storageError && (
          <p role="alert" className="mt-4 text-sm">
            Mahalliy xotira ochilmadi. O‘zgarishlar joriy seansda saqlanadi.
          </p>
        )}
      </main>
    </div>
  );
}
