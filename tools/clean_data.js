// Clean test data. MODE=dry prints what would happen; MODE=apply backs up then deletes.
const admin = require('firebase-admin');
admin.initializeApp({ credential: admin.credential.cert(JSON.parse(process.env.SA)), storageBucket: 'templeapp-cf43e.firebasestorage.app' });
const APPLY = process.env.MODE === 'apply';
const KEEP_PHONES = ['9989034132', '9948036153'];
const db = admin.firestore();
const digits = v => String(v || '').replace(/\D/g, '').slice(-10);
(async () => {
  const wipe = ['donations', 'membercards', 'prayer_requests', 'notifications'];
  const all = ['members', 'admins', 'phoneIndex', ...wipe];
  const members = await db.collection('members').get();
  const keepM = members.docs.filter(d => KEEP_PHONES.includes(digits(d.get('phone') || d.get('phoneE164'))));
  const delM = members.docs.filter(d => !keepM.includes(d));
  const admins = await db.collection('admins').get();
  const isKeepAdmin = d => String(d.get('role') || '').toLowerCase().includes('super') || String(d.get('username') || '').toLowerCase() === 'admin2';
  const keepA = admins.docs.filter(isKeepAdmin), delA = admins.docs.filter(d => !isKeepAdmin(d));
  const idx = await db.collection('phoneIndex').get();
  const delIdx = idx.docs.filter(d => !KEEP_PHONES.includes(digits(d.id)));
  console.log(`members: keep ${keepM.length}, delete ${delM.length}`);
  console.log(`admins: keep ${keepA.length} (roles: ${keepA.map(d => d.get('role')).join(',')}), delete ${delA.length} (roles: ${delA.map(d => d.get('role')).join(',')})`);
  console.log(`phoneIndex: delete ${delIdx.length} of ${idx.size}`);
  for (const c of wipe) console.log(`${c}: delete ${(await db.collection(c).get()).size}`);
  if (!APPLY) return console.log('DRY RUN - nothing changed');
  // private backup in the bucket (not readable by app users)
  const dump = {};
  for (const c of all) dump[c] = (await db.collection(c).get()).docs.map(d => ({ id: d.id, data: d.data() }));
  const name = `backups/pre-clean-${new Date().toISOString().slice(0, 10)}.json`;
  await admin.storage().bucket().file(name).save(JSON.stringify(dump));
  console.log('backup saved:', name);
  const del = async docs => { for (let i = 0; i < docs.length; i += 400) { const b = db.batch(); docs.slice(i, i + 400).forEach(d => b.delete(d.ref)); await b.commit(); } };
  await del(delM); await del(delA); await del(delIdx);
  for (const c of wipe) await del((await db.collection(c).get()).docs);
  for (const d of delA) { try { await admin.auth().deleteUser(d.id); } catch (e) { console.log('auth user not deleted:', e.code); } }
  console.log('DONE');
})();
