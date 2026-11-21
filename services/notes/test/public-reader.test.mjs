import assert from 'node:assert/strict';
import {test} from 'node:test';
import worker from '../public-worker.mjs';

test('old reader operations never access the archive', async () => {
  const env = {get DB() { throw new Error('Public handler touched the archive'); }};
  for (const path of ['notes', 'comments', 'votes', 'selection', 'selection/auth', 'proposals']) {
    for (const method of ['GET', 'POST', 'DELETE', 'OPTIONS']) {
      const response = await worker.fetch(new Request('https://example.org/api/' + path, {method}), env);
      assert.equal(response.status, 410);
      assert.deepEqual(await response.json(), {error: 'This service is retired.'});
    }
  }
});
