(function (Drupal, once) {
  Drupal.behaviors.ammunitionMenuToggle = {
    attach(context) {
      once('ammunition-menu-toggle', '#menu-toggle', context).forEach((button) => {
        const takeoverId = button.getAttribute('aria-controls');
        const takeover = takeoverId ? document.getElementById(takeoverId) : null;

        if (!takeover) {
          return;
        }

        const setState = (isOpen) => {
          button.setAttribute('aria-expanded', isOpen ? 'true' : 'false');
          button.setAttribute('data-expanded', isOpen ? 'true' : 'false');
          button.classList.toggle('is-open', isOpen);
          takeover.classList.toggle('hidden', !isOpen);
          takeover.classList.toggle('flex', isOpen);
          document.documentElement.classList.toggle('overflow-hidden', isOpen);
        };

        button.addEventListener('click', () => {
          const currentlyOpen = button.getAttribute('aria-expanded') === 'true';
          setState(!currentlyOpen);
        });
      });
    },
  };
})(Drupal, once);
