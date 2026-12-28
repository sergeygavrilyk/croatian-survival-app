/** Замість next/link: звичайне посилання, перехід — без перезавантаження. */
import type { ComponentProps, MouseEvent } from 'react';
import { navigate } from './router';

type LinkProps = ComponentProps<'a'> & { href: string; prefetch?: boolean | null; replace?: boolean; scroll?: boolean };

export default function Link({ href, prefetch, replace, scroll, onClick, ...rest }: LinkProps) {
  void prefetch;
  void scroll;
  const handleClick = (event: MouseEvent<HTMLAnchorElement>) => {
    onClick?.(event);
    if (event.defaultPrevented || rest.target === '_blank') return;
    event.preventDefault();
    navigate(href, { replace });
  };
  return <a {...rest} href={href} onClick={handleClick} />;
}
