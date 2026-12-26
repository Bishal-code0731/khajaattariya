{{flutter_js}}
{{flutter_build_config}}

(() => {
  const early = (rel, href, as) => {
    const link = document.createElement('link');
    Object.assign(link, { rel, href, crossOrigin: 'anonymous' });
    if (as) link.as = as;
    document.head.append(link);
  };

  // On a first visit, fetch what the first page needs together and not one after
  // the other. Later the service worker has the files. Asking early would then
  // bring back the old ones after an update.
  if (!navigator.serviceWorker?.controller) {
    // The same choice between the two builds of CanvasKit as in flutter.js.
    const chromium = window.ImageDecoder && Intl.v8BreakIterator && Intl.Segmenter;
    const canvasKit = `https://www.gstatic.com/flutter-canvaskit/${_flutter.buildConfig.engineRevision}/${chromium ? 'chromium/' : ''}canvaskit`;
    early('modulepreload', `${canvasKit}.js`);
    for (const file of [
      `${canvasKit}.wasm`,
      'assets/FontManifest.json', 'assets/AssetManifest.bin.json',
      'assets/fonts/MaterialIcons-Regular.otf',
      ...['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold'].map((w) => `assets/assets/fonts/Mukta-${w}.ttf`),
      // Flutter's own spare font. The address belongs to the Flutter version.
      'https://fonts.gstatic.com/s/roboto/v32/KFOmCnqEu92Fr1Me4GZLCzYlKw.woff2',
    ]) early('preload', file, 'fetch');
  }
  fetch('assets/.env').then((r) => r.text()).then((env) => {
    const backend = env.match(/^SUPABASE_URL=["']?(https:[^"'\s]+)/m);
    if (backend) early('preconnect', backend[1]);
  }).catch(() => {});

  // After an update, wait for the new version. With the usual 4 seconds, a slow
  // connection starts the old app under the new page.
  _flutter.loader.load({
    serviceWorkerSettings: { serviceWorkerVersion: {{flutter_service_worker_version}}, timeoutMillis: 30000 },
  });
})();
