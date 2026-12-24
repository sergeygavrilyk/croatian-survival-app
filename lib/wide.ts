/**
 * Дві колонки поруч із меню (docs/DESIGN_SYSTEM.md §13): від 1120 px — клас `wide:` (`--breakpoint-wide` у globals.css),
 * тобто комп'ютер і горизонтальний iPad. Вужче — одна колонка, як на телефоні. Від 1280 px (`xl:`) колонки просторіші.
 */
export const WIDE_QUERY = '(min-width: 70rem)';

/** Широкий вміст сторінки з меню: до 1040 px + поля. Додається до звичайних `mx-auto max-w-2xl px-5`. */
export const WIDE_CONTAINER = 'wide:max-w-280 wide:px-6 xl:px-10';
