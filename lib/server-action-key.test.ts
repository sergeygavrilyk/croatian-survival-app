import { test } from 'node:test';
import assert from 'node:assert/strict';
import { serverActionKey } from './server-action-key.ts';

test('той самий секрет — той самий ключ у кожній збірці; 32 байти для AES-256', () => {
  const a = serverActionKey({ SUPABASE_SERVICE_ROLE_KEY: 'secret-1' });
  assert.equal(a, serverActionKey({ SUPABASE_SERVICE_ROLE_KEY: 'secret-1' }));
  assert.equal(Buffer.from(a!, 'base64').length, 32);
  assert.notEqual(a, serverActionKey({ SUPABASE_SERVICE_ROLE_KEY: 'secret-2' }));
  assert.ok(!Buffer.from(a!, 'base64').toString('latin1').includes('secret'));
});

test('власне значення має перевагу; без секрету — ключ вибирає Next.js', () => {
  assert.equal(serverActionKey({ NEXT_SERVER_ACTIONS_ENCRYPTION_KEY: ' own ', SUPABASE_SERVICE_ROLE_KEY: 's' }), 'own');
  assert.equal(serverActionKey({}), undefined);
  assert.equal(serverActionKey({ SUPABASE_SERVICE_ROLE_KEY: ' ' }), undefined);
});
