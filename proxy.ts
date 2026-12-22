import { createServerClient } from '@supabase/ssr';
import { NextResponse, type NextRequest } from 'next/server';
import { UID_COOKIE } from '@/lib/offline-queue';
import { getSessionUser } from '@/lib/session-user';

export async function proxy(request: NextRequest) {
  let supabaseResponse = NextResponse.next({
    request,
  });

  const supabase = createServerClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
    {
      cookies: {
        getAll() {
          return request.cookies.getAll();
        },
        setAll(cookiesToSet) {
          cookiesToSet.forEach(({ name, value }) => request.cookies.set(name, value));
          supabaseResponse = NextResponse.next({
            request,
          });
          cookiesToSet.forEach(({ name, value, options }) =>
            supabaseResponse.cookies.set(name, value, options)
          );
        },
      },
    }
  );

  const user = await getSessionUser(supabase);

  // Список шляхів, які потребують авторизації
  const protectedPaths = ['/lessons', '/lesson', '/trainer', '/assessment', '/practice'];
  const isProtected = protectedPaths.some((path) => request.nextUrl.pathname.startsWith(path));

  if (isProtected && !user) {
    const url = request.nextUrl.clone();
    url.pathname = '/login';
    return NextResponse.redirect(url);
  }

  // Якщо авторизований користувач зайшов на /login, відправляємо його на уроки
  if (request.nextUrl.pathname === '/login' && user) {
    const url = request.nextUrl.clone();
    url.pathname = '/lessons';
    return NextResponse.redirect(url);
  }

  // Офлайн-черга (lib/offline-queue.ts): телефон має знати, чия черга, навіть без мережі — id користувача
  // в cookie, яке читає браузер (не секрет: це не ключ доступу; сервер однаково перевіряє вхід)
  const uidCookie = request.cookies.get(UID_COOKIE)?.value;
  if (user && uidCookie !== user.id) {
    supabaseResponse.cookies.set(UID_COOKIE, user.id, { path: '/', sameSite: 'lax', maxAge: 60 * 60 * 24 * 400, httpOnly: false, secure: request.nextUrl.protocol === 'https:' });
  } else if (!user && uidCookie) {
    supabaseResponse.cookies.delete(UID_COOKIE);
  }

  return supabaseResponse;
}

export const config = {
  matcher: [
    /*
     * Застосовуємо до всіх шляхів, крім статики (зображень, шрифтів, api тощо)
     */
    '/((?!_next/static|_next/image|api|favicon.ico|.*\\.(?:svg|png|jpg|jpeg|gif|webp)$).*)',
  ],
};