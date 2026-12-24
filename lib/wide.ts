/**
 * Дві колонки на комп'ютері (docs/DESIGN_SYSTEM.md §13): від 1280 px (`xl`), коли поруч із меню (232 px) вистачає
 * місця на обидві. Вужче — одна колонка, як на телефоні й планшеті.
 */
export const WIDE_QUERY = '(min-width: 1280px)';

/** Широкий вміст сторінки з меню: 1040 px + поля. Додається до звичайних `mx-auto max-w-2xl px-5`. */
export const WIDE_CONTAINER = 'xl:max-w-280 xl:px-10';
