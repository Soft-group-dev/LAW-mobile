import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";
import tailwindcss from "@tailwindcss/vite";

export default defineConfig({
  base: "./",
  plugins: [react(), tailwindcss()],
  build: {
    target: ["chrome111", "safari15"],
    cssTarget: ["chrome111", "safari15"],
    assetsInlineLimit: Infinity,
  },
});
