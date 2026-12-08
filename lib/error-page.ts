/**
 * Тексти сторінок помилок (docs/DESIGN_SYSTEM.md §11): людською мовою, українською,
 * завжди «прогрес збережено» і одна зрозуміла дія. Ніколи не «500 Internal Server Error».
 */

export interface ErrorPageCopy {
  title: string;
  text: string;
}

/** Несподівана помилка на сторінці (`app/error.tsx`). Без мережі — підказка про інтернет. */
export function errorPageCopy(online: boolean): ErrorPageCopy {
  if (!online) {
    return {
      title: 'Немає інтернету',
      text: 'Ваш прогрес збережено. Перевірте інтернет і спробуйте ще раз.',
    };
  }
  return {
    title: 'Щось пішло не так',
    text: 'Ваш прогрес збережено. Спробуйте ще раз — зазвичай це допомагає.',
  };
}

/** Помилка в кореневому макеті (`app/global-error.tsx`): повтор — перезавантаження сторінки. */
export const GLOBAL_ERROR_COPY: ErrorPageCopy = {
  title: 'Щось пішло не так',
  text: 'Ваш прогрес збережено. Спробуйте відкрити сторінку ще раз.',
};

/** Сторінки за адресою немає (`app/not-found.tsx`). */
export const NOT_FOUND_COPY: ErrorPageCopy = {
  title: 'Сторінку не знайдено',
  text: 'Можливо, посилання застаріло або в адресі помилка. Ваш прогрес збережено.',
};
