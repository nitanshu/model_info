// Lightweight UJS handler for method and confirm links without requiring jQuery.
document.addEventListener('click', function (event) {
  var link = event.target.closest('a[data-confirm], a[data-method]');
  if (!link) return;

  var message = link.getAttribute('data-confirm');
  if (message && !window.confirm(message)) {
    event.preventDefault();
    return;
  }

  var method = link.getAttribute('data-method');
  if (method && method.toLowerCase() !== 'get') {
    event.preventDefault();
    var form = document.createElement('form');
    form.method = 'POST';
    form.action = link.getAttribute('href');
    form.style.display = 'none';

    var methodInput = document.createElement('input');
    methodInput.type = 'hidden';
    methodInput.name = '_method';
    methodInput.value = method;
    form.appendChild(methodInput);

    var csrfMeta = document.querySelector('meta[name="csrf-token"]');
    if (csrfMeta) {
      var csrfInput = document.createElement('input');
      csrfInput.type = 'hidden';
      csrfInput.name = 'authenticity_token';
      csrfInput.value = csrfMeta.getAttribute('content');
      form.appendChild(csrfInput);
    }

    document.body.appendChild(form);
    form.submit();
  }
});
