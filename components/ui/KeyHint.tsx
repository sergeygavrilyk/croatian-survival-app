/** Клавіша й що вона робить: «[→] знаю». Показуємо лише де є мишка й клавіатура (`lg:pointer-fine:`). */
export default function KeyHint({ keys, children }: { keys: string; children: React.ReactNode }) {
  return (
    <span className="flex items-center gap-1.5">
      <kbd className="flex h-6 min-w-6 items-center justify-center rounded-md border border-line-strong bg-surface px-1.5 font-sans">{keys}</kbd>
      {children}
    </span>
  );
}
