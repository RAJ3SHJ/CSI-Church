// Read-only: prints how many documents each collection holds (no personal data).
const admin = require('firebase-admin');
admin.initializeApp({ credential: admin.credential.cert(JSON.parse(process.env.SA)), storageBucket: 'templeapp-cf43e.firebasestorage.app' });
const cols = ['members','admins','phoneIndex','membercards','fy_controls','events','announcements','notices','contacts','gallery','frontpage','pastors','generalupdates','fcmTokens','donations','monthly_commitments','prayer_requests','videos','notifications','bulletins','categories','notification_queue'];
(async () => {
  const db = admin.firestore();
  for (const c of cols) {
    try {
      const snap = await db.collection(c).get();
      let min = null, max = null;
      snap.forEach(d => { const t = d.get('createdAt'); const ms = t && t.toMillis ? t.toMillis() : null; if (ms) { if (min === null || ms < min) min = ms; if (max === null || ms > max) max = ms; } });
      const f = ms => ms ? new Date(ms).toISOString().slice(0, 10) : '-';
      console.log(`${c}: ${snap.size} docs, createdAt ${f(min)} .. ${f(max)}`);
    } catch (e) { console.log(`${c}: error ${e.code || e.message}`); }
  }
  try {
    const [files] = await admin.storage().bucket().getFiles();
    const by = {};
    files.forEach(f => { const k = f.name.split('/').slice(0, 2).join('/'); by[k] = (by[k] || 0) + 1; });
    console.log('storage files by folder:', JSON.stringify(by));
  } catch (e) { console.log('storage error', e.message); }
})();
