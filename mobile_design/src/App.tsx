import { useEffect, useId, useState } from "react";
import LegalDemo from "./LegalDemo";

const sculptureNames = [
  "Adolat tarozisi va qonun kitobi",
  "Yozilayotgan huquqiy hujjat",
  "Qonun kitoblari orasida qidiruv",
  "Shartnoma va huquqiy himoya",
  "Ikki tildagi huquqiy hujjatlar",
  "Ochilib borayotgan huquq kitobi",
  "Huquqshunoslar hamkorligi",
];

// Legal objects share the existing mint material, but have distinct motion rigs.
function Sculpture({
  variant = 0,
  hero = false,
  paused = false,
}: {
  variant?: number;
  hero?: boolean;
  paused?: boolean;
}) {
  const id = useId().replaceAll(":", "");
  const [reduced, setReduced] = useState(
    () => window.matchMedia("(prefers-reduced-motion: reduce)").matches,
  );
  useEffect(() => {
    const media = window.matchMedia("(prefers-reduced-motion: reduce)");
    const change = () => setReduced(media.matches);
    media.addEventListener("change", change);
    return () => media.removeEventListener("change", change);
  }, []);
  const moving = !reduced && !paused;
  const fill = `url(#${id}-material)`;
  const dark = `url(#${id}-forest)`;
  const motion = (attributeName: string, values: string, delay = 0, dur = 8) =>
    moving ? (
      <animate
        attributeName={attributeName}
        values={values}
        dur={`${dur}s`}
        begin={`${-delay}s`}
        repeatCount="indefinite"
        calcMode="spline"
        keyTimes="0;.5;1"
        keySplines=".45 0 .3 1;.45 0 .3 1"
      />
    ) : null;
  const float = (x = 0, y = -8, delay = 0) =>
    moving ? (
      <animateTransform
        attributeName="transform"
        type="translate"
        values={`0 0;${x} ${y};0 0`}
        dur="8s"
        begin={`${-delay}s`}
        repeatCount="indefinite"
        calcMode="spline"
        keyTimes="0;.5;1"
        keySplines=".45 0 .3 1;.45 0 .3 1"
      />
    ) : null;
  const lines = (x: number, y: number, width = 70) => (
    <g stroke="#739781" strokeWidth="3" strokeLinecap="round">
      {[0, 1, 2, 3].map((i) => (
        <path key={i} d={`M${x} ${y + i * 16}h${i === 3 ? width * 0.6 : width}`} />
      ))}
    </g>
  );
  const book = (
    <g>
      <path d="m67 242 116-27 130 27-121 45Z" fill={dark} />
      <path d="m69 230 114-27 127 26v14l-118 33-123-31Z" fill="#C5D9CB" />
      <path
        d="m70 233 119 29 119-27m-238 4 119 29 119-27"
        fill="none"
        stroke="#F8FBF8"
        strokeWidth="2"
      />
      <path d="M70 227q65-36 119-2 55-35 121 2l-121 34Z" fill={fill} />
      <path d="M189 225v35" stroke="#83aa92" strokeWidth="2" />
    </g>
  );
  const document = (
    <g>
      <path d="m121 63 113 9 30 34-13 155-144-13Z" fill={fill} stroke="#9abdA5" />
      <path d="m234 72-3 36 33-2Z" fill="#A8D5BA" />
      {lines(136, 133, 82)}
      <path
        d="m132 216 16 2m6 1q13-20 14-2t18-4"
        fill="none"
        stroke="#234D3C"
        strokeWidth="2"
        strokeLinecap="round"
      />
    </g>
  );
  return (
    <svg
      viewBox="0 0 380 330"
      className={`h-full w-full overflow-visible ${hero ? "law-hero" : ""}`}
      role="img"
      aria-label={sculptureNames[variant]}
    >
      <defs>
        <linearGradient id={`${id}-material`} x1="0" y1="0" x2="1" y2="1">
          <stop stopColor="#F8FBF8" />
          <stop offset=".48" stopColor="#DDEEE3" />
          <stop offset="1" stopColor="#91BA9E" />
        </linearGradient>
        <linearGradient id={`${id}-forest`} x1="0" y1="0" x2="1" y2=".7">
          <stop stopColor="#608E73" />
          <stop offset=".5" stopColor="#234D3C" />
          <stop offset="1" stopColor="#173D2C" />
        </linearGradient>
        <filter id={`${id}-shadow`} x="-50%" y="-50%" width="200%" height="220%">
          <feGaussianBlur stdDeviation="10" />
        </filter>
        <filter id={`${id}-depth`} x="-50%" y="-50%" width="200%" height="220%">
          <feDropShadow dx="0" dy="9" stdDeviation="6" floodColor="#234D3C" floodOpacity=".18" />
        </filter>
      </defs>
      <path
        d="M77 281Q190 260 309 281Q195 305 77 281"
        fill="#234D3C"
        opacity=".13"
        filter={`url(#${id}-shadow)`}
      >
        {motion("opacity", ".13;.08;.13")}
      </path>
      <g filter={`url(#${id}-depth)`}>
        {variant === 0 && (
          <g>
            {book}
            <path d="m160 224 28-10 29 10v8l-29 10-28-10Z" fill={dark} />
            <path d="M183 77h12v147h-12Z" fill={dark} />
            <path d="m189 44 13 18-13 17-13-17Z" fill={fill} stroke="#91BA9E" />
            <path
              d="M99 103Q145 75 189 89q48-14 94 14"
              fill="none"
              stroke={dark}
              strokeWidth="10"
              strokeLinecap="round"
            >
              {motion(
                "d",
                "M99 103Q145 75 189 89q48-14 94 14;M99 96Q145 80 189 89q48-10 94 21;M99 103Q145 75 189 89q48-14 94 14",
              )}
            </path>
            {[0, 1].map((i) => (
              <g key={i} transform={`translate(${i * 177} 0)`}>
                <g>
                  {float(0, i ? -7 : 7, 0)}
                  <path
                    d="m100 107-32 63m32-63 32 63"
                    fill="none"
                    stroke="#608E73"
                    strokeWidth="2"
                  />
                  <path d="M61 169h79q-3 29-39 29t-40-29Z" fill={fill} stroke="#9ABDAB" />
                  <path d="M62 169q39 10 77 0" fill="none" stroke="#F8FBF8" strokeWidth="3" />
                </g>
              </g>
            ))}
          </g>
        )}
        {variant === 1 && (
          <>
            <g opacity=".6" transform="translate(18 12)">
              {document}
            </g>
            <g>
              {float(-5, -8)}
              {document}
              <path d="M134 117h40" stroke="#234D3C" strokeWidth="5" strokeLinecap="round" />
              <path
                d="M135 197h78"
                stroke="#234D3C"
                strokeWidth="3"
                strokeDasharray="78"
                strokeDashoffset="0"
              >
                {motion("stroke-dashoffset", "78;0;78", 1)}
              </path>
            </g>
            <g>
              {float(8, -15, 1)}
              <path d="m254 141 13 6-47 86-17 10 4-20Z" fill={dark} />
              <path d="m254 141 5-10q4-7 11-3l3 2q5 3 2 9l-8 8Z" fill="#A8D5BA" />
              <path d="m203 243 4-20 13 10Z" fill="#F8FBF8" />
            </g>
          </>
        )}
        {variant === 2 && (
          <>
            {[0, 1, 2].map((i) => (
              <g key={i} transform={`translate(${i * 47} ${-i * 12})`}>
                <g>
                  {float(0, -9, i)}
                  <path d="m100 113 40-14 25 12v155l-40 16-25-12Z" fill={i === 1 ? dark : fill} />
                  <path d="m105 118 20 9v146l-20-8Z" fill="#A8D5BA" />
                  <path
                    d="m132 134 25-10m-25 22 25-10m-25 95 25-10"
                    stroke="#F8FBF8"
                    strokeWidth="3"
                  />
                </g>
              </g>
            ))}
            <g>
              {float(12, -13, 2)}
              <path d="m253 218 30 33" stroke={dark} strokeWidth="14" strokeLinecap="round" />
              <circle
                cx="235"
                cy="193"
                r="35"
                fill="#F8FBF8"
                fillOpacity=".7"
                stroke={dark}
                strokeWidth="9"
              />
              <path d="m219 194 10 9 20-24" fill="none" stroke="#608E73" strokeWidth="4" />
            </g>
          </>
        )}
        {variant === 3 && (
          <>
            <g transform="translate(-23 0)">{document}</g>
            <g>
              {float(-4, -9)}
              <path d="m258 133 49 19v47q0 43-49 68-49-25-49-68v-47Z" fill={dark} />
              <path
                d="m258 146 37 14v38q0 34-37 54-37-20-37-54v-38Z"
                fill="none"
                stroke="#A8D5BA"
                strokeWidth="2"
              />
              <path
                d="m237 199 15 15 28-36"
                fill="none"
                stroke="#DDEEE3"
                strokeWidth="6"
                strokeLinecap="round"
                strokeLinejoin="round"
                strokeDasharray="70"
              >
                {motion("stroke-dashoffset", "70;0;70", 1)}
              </path>
            </g>
          </>
        )}
        {variant === 4 && (
          <>
            {[-1, 1].map((direction, i) => (
              <g key={i} transform={`translate(${direction * 54} ${i * 17}) scale(.85)`}>
                <g>
                  {float(direction * 12, -10, i * 2)}
                  {document}
                  <text x="152" y="119" fill="#234D3C" fontSize="26" fontWeight="600">
                    {i ? "EN" : "UZ"}
                  </text>
                </g>
              </g>
            ))}
            <g stroke="#234D3C" strokeWidth="3" fill="none" strokeLinecap="round">
              <path d="M168 246h48m-7-7 7 7-7 7M216 267h-48m7-7-7 7 7 7" />
              {float(5, 0)}
            </g>
          </>
        )}
        {variant === 5 && (
          <>
            <g>
              {float(0, -5)}
              {book}
              {[0, 1, 2].map((i) => (
                <path
                  key={i}
                  d={`M80 ${216 - i * 8}Q140 ${176 - i * 10} 189 213Q242 ${176 - i * 10} 299 ${216 - i * 8}L189 249Z`}
                  fill={fill}
                  stroke="#A8D5BA"
                  strokeWidth=".8"
                >
                  {motion(
                    "d",
                    `M80 ${216 - i * 8}Q140 ${176 - i * 10} 189 213Q242 ${176 - i * 10} 299 ${216 - i * 8}L189 249Z;M90 ${199 - i * 10}Q145 ${128 - i * 12} 189 210Q236 ${145 - i * 10} 291 ${208 - i * 9}L189 249Z;M80 ${216 - i * 8}Q140 ${176 - i * 10} 189 213Q242 ${176 - i * 10} 299 ${216 - i * 8}L189 249Z`,
                    i * 0.6,
                  )}
                </path>
              ))}
              <path d="M189 211v38" stroke="#608E73" strokeWidth="2" />
              <text x="150" y="136" fill="#234D3C" fontSize="18" fontWeight="600" letterSpacing="4">
                QONUN
              </text>
            </g>
          </>
        )}
        {variant === 6 && (
          <>
            <path d="m80 238 110-35 110 35-110 45Z" fill={fill} />
            <path d="m80 238 110 31 110-31v13l-110 34-110-34Z" fill="#A8D5BA" />
            {[-1, 1].map((d, i) => (
              <g key={i} transform={`translate(${d * 57} 0)`}>
                <g>
                  {float(-d * 10, -4, i)}
                  <path d="m166 128 24-8 24 8v92l-24 10-24-10Z" fill={dark} />
                  <path d="m161 119 29-11 29 11v14l-29 11-29-11Z" fill={fill} />
                  <path d="m160 217 30 10 30-10v13l-30 11-30-11Z" fill="#608E73" />
                </g>
              </g>
            ))}
            <g>
              {float(0, -5)}
              <path d="m130 99 60-31 60 31-60 22Z" fill={fill} />
              <path d="m130 99 60 22 60-22v13l-60 22-60-22Z" fill="#91BA9E" />
              <path
                d="m181 95 6 6 12-14"
                fill="none"
                stroke="#234D3C"
                strokeWidth="3"
                strokeLinecap="round"
              />
            </g>
          </>
        )}
      </g>
    </svg>
  );
}

export default function App() {
  return <LegalDemo Sculpture={Sculpture} />;
}
