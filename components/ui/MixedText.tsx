import Hr from './Hr';
import { isUkrainian } from '@/lib/lesson-flow';

/** Український текст із хорватськими словами в «лапках»: хорватське — з lang="hr" (для читача екрана) і напівжирним. */
export default function MixedText({ text }: { text: string }) {
  return (
    <>
      {text.split(/(«[^»]*»)/).map((part, i) =>
        part.startsWith('«') && !isUkrainian(part) ? (
          <Hr key={i} className="font-semibold">
            {part.slice(1, -1)}
          </Hr>
        ) : (
          <span key={i}>{part}</span>
        ),
      )}
    </>
  );
}
