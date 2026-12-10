let cachedApp = null;
let initError = null;

function loadApp() {
  if (cachedApp) return cachedApp;
  if (initError) throw initError;
  try {
    const serverModule = require('../dist/server');
    cachedApp = serverModule.default || serverModule;
    return cachedApp;
  } catch (err) {
    initError = err;
    console.error('[Vercel Init Error]', err);
    throw err;
  }
}

module.exports = (req, res) => {
  try {
    const app = loadApp();
    return app(req, res);
  } catch (err) {
    console.error('[Vercel Handler Error]', err);
    res.statusCode = 500;
    res.setHeader('Content-Type', 'application/json');
    res.end(
      JSON.stringify({
        success: false,
        message: 'Serverless function initialization failed.',
        error: err && err.message ? err.message : String(err),
      })
    );
  }
};
