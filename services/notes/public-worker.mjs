// The public catalogue is static. Keep the old database bound and untouched.
export default {
  fetch(request) {
    const path = new URL(request.url).pathname;
    const headers = {'Cache-Control': 'no-store'};
    if (request.method === 'GET' && (path === '/' || path === '/health')) {
      return Response.json(path === '/health' ? {ok: true} : {
        website: 'https://vaclavrozhon.github.io/atlas/', read_only: true
      }, {headers});
    }
    return Response.json({error: 'This service is retired.'}, {status: 410, headers});
  }
};
