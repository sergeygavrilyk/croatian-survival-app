import type { Metadata, Viewport } from "next";
import localFont from "next/font/local";
import "./globals.css";
import AnalyticsSession from "@/components/AnalyticsSession";
import WebVitals from "@/components/WebVitals";
import MotionProvider from "@/components/MotionProvider";
import BottomNav from "@/components/ui/BottomNav";
import OfflineSync from "@/components/OfflineSync";
import InstallPromptCapture from "@/components/InstallPromptCapture";
import OfflineRefresh from "@/components/OfflineRefresh";

// Fixel (MacPaw, OFL) — один шрифт для тексту й заголовків (docs/DESIGN_SYSTEM.md §4): має всі українські
// й хорватські літери. Файл збирає scripts/fonts/build_fixel.sh.
const fixel = localFont({ src: "./fonts/fixel-text.woff2", weight: "400 700", display: "swap", variable: "--font-fixel" });

// Масштабування не блокуємо (§98, WCAG 1.4.4). viewportFit — для safe-area на iPhone.
export const viewport: Viewport = {
  themeColor: "#2563eb",
  width: "device-width",
  initialScale: 1,
  viewportFit: "cover",
};

export const metadata: Metadata = {
  title: "Croatian Survival App",
  description: "Вивчай хорватську мову швидко та ефективно",
  manifest: "/manifest.json",
  appleWebApp: {
    capable: true,
    statusBarStyle: "default",
    title: "Хорватська",
  },
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="uk" className={fixel.variable}>
      <body className="font-sans bg-canvas text-ink antialiased" suppressHydrationWarning>
        <AnalyticsSession />
        {/* швидкість сторінок у реальних користувачів: LCP / INP / CLS → подія web_vital */}
        <WebVitals />
        <MotionProvider>
          {children}
          <BottomNav />
        </MotionProvider>
        {/* офлайн без втрат: тиха відправка черги прогресу, щойно є мережа (§76) */}
        <OfflineSync />
        <InstallPromptCapture />
        <OfflineRefresh />
      </body>
    </html>
  );
}
