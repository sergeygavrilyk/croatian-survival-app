import Hr from './Hr';
import { isUkrainian } from '@/lib/lesson-flow';

/** Український текст із хорватськими словами в «лапках»: хорватське — у <Hr>. */
export default function QuestionText({ text }: { text: string }) {
  const parts = text.split(/(«[^»]*»)/);
  return (
    <>
      {parts.map((p, i) =>
        p.startsWith('«') && !isUkrainian(p) ? (
          <Hr key={i}>{p}</Hr>
        ) : (
          <span key={i}>{p}</span>
        ),
      )}
    </>
  );
}
