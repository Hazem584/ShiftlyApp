(function () {
  var STORAGE_KEY = 'shiftly_site_lang';

  function resolveInitialLang() {
    var params = new URLSearchParams(window.location.search);
    var q = params.get('lang');
    if (q === 'en' || q === 'ar') return q;
    var saved = localStorage.getItem(STORAGE_KEY);
    return saved === 'en' || saved === 'ar' ? saved : 'ar';
  }

  function applyLang(lang) {
    var root = document.documentElement;
    root.lang = lang;
    root.dir = lang === 'ar' ? 'rtl' : 'ltr';
    if (document.body) document.body.dataset.lang = lang;

    var title = lang === 'ar' ? root.dataset.titleAr : root.dataset.titleEn;
    if (title) document.title = title;

    var toggle = document.getElementById('lang-toggle');
    if (toggle) {
      toggle.textContent = lang === 'ar' ? 'English' : 'العربية';
      toggle.setAttribute('aria-label', lang === 'ar' ? 'Switch to English' : 'التبديل إلى العربية');
    }
    localStorage.setItem(STORAGE_KEY, lang);
  }

  document.addEventListener('DOMContentLoaded', function () {
    applyLang(resolveInitialLang());
    var toggle = document.getElementById('lang-toggle');
    if (toggle) {
      toggle.addEventListener('click', function () {
        var current = document.documentElement.lang === 'en' ? 'en' : 'ar';
        applyLang(current === 'ar' ? 'en' : 'ar');
      });
    }
  });
})();
