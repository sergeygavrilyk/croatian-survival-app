/** Замість next/headers: дії сайту дізнаються з нього лише про пристрій (аналітика). */
export async function headers(): Promise<Headers> {
  return new Headers({ 'user-agent': navigator.userAgent });
}
