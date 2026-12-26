// Khalti only returns to a web address, so this page hands the payment back to the app.
(function () {
  var pidx = new URLSearchParams(location.search).get('pidx') || '';
  if (!/^[A-Za-z0-9_-]{6,100}$/.test(pidx)) return;
  var link = 'khajaattariya://payment/khalti-callback?pidx=' + pidx;
  document.getElementById('open').href = link;
  location.href = link;
})();
