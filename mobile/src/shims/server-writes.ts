/** Замість utils/supabase/server-writes.ts: службовий ключ — лише на сервері, у застосунку таких записів немає. */
function serverOnly(): never {
  throw new Error('Ця дія потребує сервера');
}

export { serverOnly as serverWriter, serverOnly as readGradingItems };

/** Лист адміністраторові надсилає лише сервер сайту; саме повідомлення в базі, тож у /admin/reports його видно. */
export function alertNewReport(): void {}
