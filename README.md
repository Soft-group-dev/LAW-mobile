# LEGAL AI

LEGAL AI — `Law-mobile` mobil dizayniga asoslangan o‘zbekcha Flutter ilovasi.

```sh
flutter pub get
flutter run
```

## Mobil dizayn

React interfeysi `mobile_design/` papkasida. Flutter Android va iOS versiyalari ilovaga qo‘shilgan `assets/mobile/index.html` faylini ochadi. Dizayn, shriftlar va SVG animatsiyalari oflayn yuklanadi. AI, profil va hujjatlar Flutter xizmatlari orqali ishlaydi.

Dizayn manbasini o‘zgartirgandan keyin ilovaga qo‘shilgan nusxani qayta yig‘ing.

```sh
pnpm --dir mobile_design install --frozen-lockfile
pnpm --dir mobile_design exec tsc --noEmit
pnpm --dir mobile_design build
```

Ilovada bosh sahifa, AI yordamchi, advokatlar qidiruvi, qonunlar, ariza va shikoyat loyihalari, shartnoma tahlili, huquqiy ta’lim, tarjimon va shaxsiy kabinet bor. Hujjat loyihalari hamda profil qurilmada saqlanadi. Loyihalarni TXT formatida eksport qilish mumkin. Shartnoma bo‘limi matn va TXT fayllarni, Android 15+ hamda iOS qurilmalarida esa matn qatlami mavjud PDF fayllarni o‘qiydi.

AI yordamchi standart holatda mahalliy yo‘riqnoma va rasmiy LexUZ havolalarini ko‘rsatadi. Tarjimon shu rejimda huquqiy atamalarni ingliz va rus tillariga tarjima qiladi. Advokat kartalari namunaviy. Amaldagi advokatlar uchun ilovada rasmiy reyestr havolasi bor.

## Gemini bilan shartnoma tahlili

Serverni ishga tushiradigan PowerShell seansida `GEMINI_API_KEY` muhit o‘zgaruvchisini [Google AI Studio](https://aistudio.google.com/apikey) kaliti bilan sozlang. Kalit serverda qoladi. Standart model `gemini-3.8-flash`. Boshqa model tanlash uchun `LEGAL_GEMINI_MODEL` o‘zgaruvchisini belgilang.

```powershell
python server/app.py
```

Android emulyatorida ilovani serverga ulash uchun boshqa terminalda quyidagini ishga tushiring.

```powershell
flutter run --dart-define=LEGAL_API_URL=http://10.0.2.2:8080
```

Shartnoma matnini kiriting yoki fayldan oling va **Gemini bilan tahlil qilish** tugmasini bosing. Tahlil alohida suhbat sahifasining birinchi xabari sifatida chiqadi. Shu sahifada berilgan savollar Gemini’ga asl shartnoma, dastlabki tahlil va oxirgi suhbat xabarlari bilan yuboriladi. Bu bo‘lim Ollama talab qilmaydi.

## Video uchrashuv

Advokatlar bo‘limida uchrashuv sanasini tanlab, video xonani yarating. Taklif havolasini suhbatdoshingizga yuboring. Har ikkala ishtirokchi bir xil havola orqali Jitsi Meet’da qo‘shiladi. Xonani boshlovchi ishtirokchi Jitsi’da tizimga kiradi. Kamera va mikrofon ruxsatlarini brauzer yoki Jitsi ilovasi so‘raydi.

Har bir namunaviy profil uchun oxirgi video uchrashuv qurilmada saqlanadi. Sana va vaqt uchrashuv eslatmasi sifatida ko‘rsatiladi. Taklifni ishtirokchilarga o‘zingiz yuborasiz.

## Generativ AI va matn tarjimasi

Ollama ishlayotgan kompyuterda modelni yuklab, lokal xizmatni ishga tushiring.

```sh
ollama pull qwen3:4b
python server/app.py
```

Android emulyatoridan kompyuterdagi xizmatga ulanish uchun quyidagi buyruqni ishlating.

```sh
flutter run --dart-define=LEGAL_API_URL=http://10.0.2.2:8080
```

Boshqa model uchun `LEGAL_MODEL` muhit o‘zgaruvchisini belgilang. Lokal ko‘prik standart holatda kompyuterning loopback interfeysida ishlaydi. Release ilovaga xizmat ulanganda HTTPS manzil va autentifikatsiyali shlyuzdan foydalaning.
