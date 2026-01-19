import { defineConfig } from "vite";
import react from "@vitejs/plugin-react-swc";
import path from "path";
import { componentTagger } from "lovable-tagger";

// https://vitejs.dev/config/
export default defineConfig(({ mode }) => ({
  server: {
    host: "0.0.0.0", // Слушать на всех интерфейсах (IPv4 и IPv6)
    port: 8081,
    strictPort: false, // Если порт занят, попробует следующий свободный
  },
  plugins: [react(), mode === "development" && componentTagger()].filter(Boolean),
  resolve: {
    alias: {
      "@": path.resolve(__dirname, "./src"),
    },
  },
  build: {
    target: "esnext",
    minify: "terser",
    terserOptions: {
      compress: {
        drop_console: mode === "production",
        drop_debugger: mode === "production",
        pure_funcs: mode === "production" ? ["console.log", "console.info"] : [],
      },
    },
    rollupOptions: {
      output: {
        manualChunks: (id) => {
          // Vendor chunks - ВАЖНО: все React-зависимости должны быть в react-vendor
          if (id.includes("node_modules")) {
            // ВСЕ что использует React должно быть в react-vendor
            if (
              id.includes("react") || 
              id.includes("react-dom") || 
              id.includes("react-router") ||
              id.includes("react-hook-form") ||
              id.includes("@hookform") ||
              id.includes("react-day-picker") ||
              id.includes("react-easy-crop") ||
              id.includes("react-resizable-panels") ||
              id.includes("embla-carousel-react") ||
              id.includes("recharts") ||
              id.includes("sonner") ||
              id.includes("next-themes") ||
              id.includes("vaul") ||
              id.includes("cmdk") ||
              id.includes("@radix-ui") ||  // Radix UI использует React
              id.includes("@tanstack/react-query") ||  // TanStack Query использует React
              id.includes("lucide-react")  // Lucide React использует React
            ) {
              return "react-vendor";
            }
            // Библиотеки, которые НЕ используют React
            if (id.includes("zod")) {
              return "form-vendor";
            }
            if (id.includes("@supabase")) {
              return "supabase-vendor";
            }
            if (id.includes("date-fns") || id.includes("clsx") || id.includes("tailwind-merge") || id.includes("class-variance-authority")) {
              return "utils-vendor";
            }
            // Остальные библиотеки - пусть Vite сам решит куда их поместить
            // Не создаем vendor chunk, чтобы избежать проблем с порядком загрузки
            return undefined;
          }
        },
        chunkFileNames: "assets/js/[name]-[hash].js",
        entryFileNames: "assets/js/[name]-[hash].js",
        assetFileNames: (assetInfo) => {
          const info = assetInfo.name?.split(".") || [];
          const ext = info[info.length - 1];
          if (/png|jpe?g|svg|gif|tiff|bmp|ico/i.test(ext)) {
            return "assets/img/[name]-[hash][extname]";
          }
          if (/woff2?|eot|ttf|otf/i.test(ext)) {
            return "assets/fonts/[name]-[hash][extname]";
          }
          return "assets/[ext]/[name]-[hash][extname]";
        },
      },
    },
    chunkSizeWarningLimit: 1000,
    sourcemap: mode === "development",
    cssCodeSplit: true,
    reportCompressedSize: true,
  },
  optimizeDeps: {
    include: [
      "react",
      "react-dom",
      "react-router-dom",
      "@tanstack/react-query",
      "@supabase/supabase-js",
    ],
  },
}));
