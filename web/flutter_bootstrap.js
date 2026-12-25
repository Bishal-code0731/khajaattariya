{{flutter_js}}
{{flutter_build_config}}

// After an update, wait for the new version. With the usual 4 seconds, a slow
// connection starts the old app under the new page.
_flutter.loader.load({
  serviceWorkerSettings: {
    serviceWorkerVersion: {{flutter_service_worker_version}},
    timeoutMillis: 30000,
  },
});
