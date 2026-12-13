{{flutter_js}}
{{flutter_build_config}}

// Use the CanvasKit files served alongside the app, including in debug mode.
_flutter.loader.load({
  config: {
    canvasKitBaseUrl: new URL('canvaskit/', document.baseURI).href,
  },
});
