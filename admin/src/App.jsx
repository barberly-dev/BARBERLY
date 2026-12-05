import { useEffect, useMemo, useRef, useState } from 'react';
import { onAuthStateChanged, sendEmailVerification, sendPasswordResetEmail, signInWithEmailAndPassword, signOut } from 'firebase/auth';
import { collection, collectionGroup, doc, getDoc, getDocs, limit, orderBy, query } from 'firebase/firestore';
import { Activity, CalendarDays, ChevronLeft, ExternalLink, LayoutDashboard, LogOut, Menu, RefreshCw, Scissors, Search, ShieldCheck, Store, Users, X, AlertCircle } from 'lucide-react';
import { auth, db, configured } from './firebase';

const pages = [
  ['home','نظرة عامة',LayoutDashboard],['shops','المحلات',Store],
  ['users','الحسابات',Users],['reservations','الحجوزات',CalendarDays],['updates','التحديثات',RefreshCw],
];
const fmtDate = (v) => {
  if (!v) return '—';
  const d = typeof v.toDate === 'function' ? v.toDate() : new Date(v);
  return Number.isNaN(d.getTime()) ? '—' : new Intl.DateTimeFormat('ar-DZ',{dateStyle:'medium',timeStyle:'short'}).format(d);
};
const label = (s) => ({open:'مفتوح',closed:'مغلق',break:'استراحة',waiting:'في الانتظار',called:'تم النداء',serving:'قيد الخدمة',completed:'مكتمل',cancelled:'ملغى',skipped:'لم يحضر',barber:'حلاق',customer:'زبون'}[s] || s || '—');

export default function App() {
 const [user,setUser]=useState(null),[allowed,setAllowed]=useState(false),[checking,setChecking]=useState(true);
 const [email,setEmail]=useState(''),[password,setPassword]=useState(''),[error,setError]=useState(''),[busy,setBusy]=useState(false);
 const [verificationRequired,setVerificationRequired]=useState(false),[resending,setResending]=useState(false),[resendMessage,setResendMessage]=useState('');
 const [resettingPassword,setResettingPassword]=useState(false),[resetMessage,setResetMessage]=useState('');
 const resendInProgress=useRef(false);
 const [page,setPage]=useState('home'),[mobile,setMobile]=useState(false),[loading,setLoading]=useState(false);
 const [data,setData]=useState({profiles:[],shops:[],reservations:[]}),[synced,setSynced]=useState(null);
 useEffect(()=>{
  if(!auth){setChecking(false);return;}
  return onAuthStateChanged(auth,async u=>{
   if(resendInProgress.current)return;
   setUser(u);setAllowed(false);
   if(!u){setChecking(false);return;}
   try{
    await u.reload();
    if(!u.emailVerified){setVerificationRequired(true);setError('يجب تأكيد البريد الإلكتروني أولاً.');await signOut(auth);}
    else {
     // Refresh the Firebase ID token so the email_verified claim is current
     // before Firestore evaluates the owner-document security rule.
     await u.getIdToken(true);
     const adminSnapshot=await getDoc(doc(db,'admins',u.uid));
     if(adminSnapshot.data()?.role==='owner'){setVerificationRequired(false);setAllowed(true);setError('');}
     else{setError('تم تأكيد البريد، لكن هذا الحساب غير مسجل كمالك في admins/{UID}.');await signOut(auth);}
    }
   }catch(e){
    const detail=e.code==='permission-denied'
     ? 'تم تسجيل الدخول، لكن Firestore رفض قراءة سجل المالك. تحقق من نشر قواعد firebase/firestore.rules ومن وجود admins/{UID} بالحقل role = owner.'
     : e.message;
    setError('تعذر التحقق من الصلاحية: '+detail);
    await signOut(auth);
   }
   finally{setChecking(false);}
  });
 },[]);
 const resendVerification=async()=>{
  if(!email.trim()||!password){setError('أدخل البريد الإلكتروني وكلمة المرور أولاً.');return;}
  resendInProgress.current=true;setResending(true);setError('');setResendMessage('');
  try{
   const credential=await signInWithEmailAndPassword(auth,email.trim(),password);
   await sendEmailVerification(credential.user);
   await signOut(auth);
   setVerificationRequired(true);setResendMessage('تم إرسال رسالة تأكيد جديدة. افحص البريد الوارد ومجلد Spam.');
  }catch(e){
   if(auth.currentUser){try{await signOut(auth);}catch{}}
   const messages={
    'auth/too-many-requests':'تم طلب رسائل كثيرة خلال وقت قصير. انتظر قليلاً ثم أعد المحاولة.',
    'auth/invalid-credential':'البريد الإلكتروني أو كلمة المرور غير صحيحة.',
    'auth/user-not-found':'لا يوجد حساب بهذا البريد الإلكتروني.',
    'auth/invalid-email':'صيغة البريد الإلكتروني غير صحيحة.',
    'auth/operation-not-allowed':'إرسال رسائل التحقق غير مفعّل في إعدادات Firebase Authentication.'
   };
   setError(messages[e.code]||'تعذر إرسال رسالة التأكيد: '+e.message);
  }finally{resendInProgress.current=false;setResending(false);}
 };
 const resetPassword=async()=>{
  if(!email.trim()){setError('أدخل البريد الإلكتروني أولاً لإرسال رابط إعادة التعيين.');return;}
  setResettingPassword(true);setError('');setResetMessage('');
  try{
   await sendPasswordResetEmail(auth,email.trim());
   setResetMessage('إذا كان البريد مسجلاً، فسيصلك رابط آمن لإعادة تعيين كلمة المرور. افحص البريد الوارد ومجلد Spam.');
  }catch(e){
   const messages={
    'auth/invalid-email':'صيغة البريد الإلكتروني غير صحيحة.',
    'auth/too-many-requests':'تم طلب روابط كثيرة خلال وقت قصير. انتظر قليلاً ثم أعد المحاولة.',
    'auth/operation-not-allowed':'إعادة تعيين كلمة المرور غير مفعّلة في Firebase Authentication.'
   };
   setError(messages[e.code]||'تعذر إرسال رابط إعادة التعيين. تحقق من البريد وحاول مجدداً.');
  }finally{setResettingPassword(false);}
 };
 const refresh=async()=>{
  if(!allowed)return;
  setLoading(true);setError('');
  try{
   const [p,s,r]=await Promise.all([
    getDocs(query(collection(db,'profiles'),limit(500))),
    getDocs(query(collection(db,'shops'),limit(300))),
    getDocs(query(collectionGroup(db,'reservations'),orderBy('createdAt','desc'),limit(300))),
   ]);
   const profiles=p.docs.map(x=>({id:x.id,...x.data()}));
   const shops=s.docs.map(x=>({id:x.id,...x.data()}));
   const reservations=r.docs.map(x=>({id:x.id,shopId:x.ref.parent.parent?.id||'',...x.data()}));
   setData({profiles,shops,reservations});setSynced(new Date());
  }catch(e){setError('تعذر تحميل البيانات: '+e.message);}
  finally{setLoading(false);}
 };
 useEffect(()=>{if(allowed)refresh();},[allowed]);
 const stats=useMemo(()=>({
  users:data.profiles.length,barbers:data.profiles.filter(x=>x.role==='barber').length,
  customers:data.profiles.filter(x=>x.role==='customer').length,shops:data.shops.length,
  open:data.shops.filter(x=>x.status==='open').length,
  active:data.reservations.filter(x=>['waiting','called','serving'].includes(x.status)).length,
 }),[data]);
 if(!configured)return <Setup/>;
 if(checking)return <div className="center">جارٍ التحقق من صلاحية الدخول…</div>;
 if(!user||!allowed)return <div className="login"><form onSubmit={async e=>{e.preventDefault();setBusy(true);setError('');setResendMessage('');try{await signInWithEmailAndPassword(auth,email.trim(),password);}catch(x){setError(x.code==='auth/invalid-credential'?'بيانات الدخول غير صحيحة.':x.message);}finally{setBusy(false);}}}>
  <div className="logo"><Scissors size={25}/> BARBERLY</div><small>بوابة المالك</small><h1>مرحباً بعودتك</h1><p>سجّل الدخول إلى لوحة إدارة المنصة.</p>
  <label>البريد الإلكتروني<input type="email" value={email} onChange={e=>setEmail(e.target.value)} required autoComplete="username"/></label>
  <label>كلمة المرور<input type="password" value={password} onChange={e=>setPassword(e.target.value)} required autoComplete="current-password"/></label>
  {error&&<div className="error"><AlertCircle size={16}/>{error}</div>}
  {resendMessage&&<div className="success-message">{resendMessage}</div>}
  {resetMessage&&<div className="success-message">{resetMessage}</div>}
  <button className="primary" disabled={busy}>{busy?'جارٍ الدخول…':'تسجيل الدخول'}</button>
  <button type="button" className="resend-button" disabled={resending||busy} onClick={resendVerification}>{resending?'جارٍ إرسال الرسالة…':'إرسال / إعادة إرسال رسالة تأكيد البريد'}</button>
  <button type="button" className="reset-button" disabled={resettingPassword||busy} onClick={resetPassword}>{resettingPassword?'جارٍ تجهيز الرابط…':'نسيت كلمة المرور؟ أرسل رابط إعادة التعيين'}</button>
  <div className="secure"><ShieldCheck size={16}/> دخول محمي للحسابات المصرّح بها</div>
 </form></div>;
 const current=pages.find(x=>x[0]===page);
 return <div className="shell">
  {mobile&&<button className="scrim" onClick={()=>setMobile(false)} aria-label="إغلاق"/>}
  <aside className={'side '+(mobile?'show':'')}><div className="brand"><div className="brand-icon"><Scissors/></div><div><b>BARBERLY</b><small>لوحة إدارة المنصة</small></div><button className="close mobile" onClick={()=>setMobile(false)}><X/></button></div>
   <small className="section-label">القائمة الرئيسية</small>
   {pages.map(([id,name,Icon])=><button key={id} className={'nav '+(page===id?'selected':'')} onClick={()=>{setPage(id);setMobile(false);}}><Icon size={18}/>{name}{page===id&&<ChevronLeft className="chev" size={16}/>}</button>)}
   <div className="side-bottom"><div className="secure"><ShieldCheck size={17}/><span>صلاحيات المالك فقط</span></div><button className="nav" onClick={()=>signOut(auth)}><LogOut size={18}/>تسجيل الخروج</button></div>
  </aside>
  <main><header><div className="heading"><button className="menu mobile" onClick={()=>setMobile(true)} aria-label="فتح القائمة"><Menu/></button><div><small>مساحة المالك</small><h2>{current?.[1]}</h2></div><span className="mode-pill">قراءة فقط</span></div><div className="head-actions"><small>{loading?'جارٍ مزامنة البيانات…':synced?'آخر مزامنة: '+fmtDate(synced):'بانتظار المزامنة'}</small><button className="icon-btn" aria-label="تحديث البيانات" title="تحديث البيانات" onClick={refresh} disabled={loading}><RefreshCw size={18}/></button><span className="avatar">{(user.email||'A')[0].toUpperCase()}</span></div></header>
   {error&&<div className="error banner"><AlertCircle size={17}/>{error}</div>}
   <section className="content">
    {page==='home'&&<><div className="intro"><div><small>ملخص المنصة</small><h1>كل شيء تحت السيطرة.</h1><p>ملخص السجلات المتاحة من قاعدة بيانات BARBERLY، يتحدث عند المزامنة.</p></div><span className="live">● متصل بقاعدة البيانات</span></div>
     <div className="stats"><Metric icon={Users} title="الحسابات المحمّلة" value={stats.users} note={stats.barbers+' حلاق · '+stats.customers+' زبون ضمن أول 500 سجل'}/><Metric icon={Store} title="المحلات المحمّلة" value={stats.shops} note={stats.open+' محل مفتوح ضمن أول 300 سجل'}/><Metric icon={Activity} title="الأدوار النشطة" value={stats.active} note="ضمن أحدث 300 حجز"/><Metric icon={CalendarDays} title="الحجوزات المحمّلة" value={data.reservations.length} note="حتى 300 سجل في هذه النسخة"/></div>
     <div className="panel"><div className="panel-head"><div><h3>أحدث الحجوزات</h3><p>آخر السجلات المحمّلة من المحلات</p></div><button className="link" onClick={()=>setPage('reservations')}>عرض الحجوزات ←</button></div><Reservations rows={data.reservations.slice(0,7)} shops={data.shops}/></div>
    </>}
    {page==='shops'&&<DataTable title="المحلات" subtitle="المحلات المسجلة في المنصة (حتى 300 سجل)." rows={data.shops} columns={[['name','اسم المحل'],['city','المدينة'],['status','الحالة'],['ownerId','معرّف المالك'],['createdAt','تاريخ الإنشاء']]} searchKeys={['name','city','ownerId']}/>}
    {page==='users'&&<DataTable title="الحسابات" subtitle="حسابات الحلاقين والزبائن (حتى 500 سجل)." rows={data.profiles} columns={[['displayName','الاسم'],['role','نوع الحساب'],['email','البريد الإلكتروني'],['phoneNumber','الهاتف'],['shopName','المحل المرتبط'],['createdAt','تاريخ التسجيل']]} searchKeys={['displayName','email','phoneNumber','uid']}/>}
    {page==='reservations'&&<><div className="page-title"><div><small>مركز المتابعة</small><h1>الحجوزات والطوابير</h1><p>أحدث السجلات المتاحة من جميع المحلات (حتى 300 حجز).</p></div><b>{data.reservations.length} سجل</b></div><Reservations rows={data.reservations} shops={data.shops} searchable/></>}
    {page==='updates'&&<><div className="page-title"><div><small>قناة الإصدارات</small><h1>تحديثات التطبيقات</h1><p>روابط نشر تطبيق الحلاق والزبون.</p></div></div><div className="update-cards"><a href="https://github.com/barberly-dev/BARBERLY-Updates/releases" target="_blank" rel="noreferrer"><Scissors/><b>تطبيق الحلاق</b><span>فتح قناة الإصدارات <ExternalLink size={15}/></span></a><a href="https://github.com/barberly-dev/BARBERLY-Updates/releases" target="_blank" rel="noreferrer"><Users/><b>تطبيق الزبون</b><span>فتح قناة الإصدارات <ExternalLink size={15}/></span></a></div><div className="note"><ShieldCheck/><p>هذه المرحلة للعرض فقط. تغيير حالة الحسابات أو المحلات أو نشر الإصدارات يحتاج خادماً موثوقاً بصلاحيات إدارية، ولن نمنح المتصفح صلاحيات خطرة مباشرة.</p></div></>}
    <footer>BARBERLY · لوحة الإدارة المركزية <span>لوحة المالك · 1.0.0</span></footer>
   </section>
  </main>
 </div>;
}
function Metric({icon:Icon,title,value,note}){return <article className="metric"><div><Icon size={20}/></div><span>{title}</span><b>{value.toLocaleString('ar-DZ')}</b><small>{note}</small></article>}
function DataTable({title,subtitle,rows,columns,searchKeys}){const [term,setTerm]=useState('');const filtered=rows.filter(r=>searchKeys.some(k=>String(r[k]||'').toLowerCase().includes(term.toLowerCase())));return <><div className="page-title"><div><small>مركز الإدارة</small><h1>{title}</h1><p>{subtitle}</p></div><b>{rows.length} سجل</b></div><SearchBox value={term} onChange={setTerm}/><div className="table-wrap"><table><thead><tr>{columns.map(c=><th key={c[0]}>{c[1]}</th>)}</tr></thead><tbody>{filtered.map(r=><tr key={r.id}>{columns.map(c=><td key={c[0]}>{c[0]==='status'||c[0]==='role'?<Pill value={r[c[0]]}/>:c[0]==='createdAt'?fmtDate(r[c[0]]):String(r[c[0]]??'—')}</td>)}</tr>)}</tbody></table>{!filtered.length&&<div className="empty">لا توجد نتائج مطابقة.</div>}</div></>}
function Reservations({rows,shops,searchable=false}){const [term,setTerm]=useState('');const list=searchable?rows.filter(r=>[r.customerName,r.customerPhone,r.shopId,r.id,String(r.queueNumber)].join(' ').toLowerCase().includes(term.toLowerCase())):rows;return <>{searchable&&<SearchBox value={term} onChange={setTerm} placeholder="ابحث بالزبون أو رقم الدور أو المحل…"/>}<div className="table-wrap"><table><thead><tr><th>الدور</th><th>الزبون</th><th>المحل</th><th>الحالة</th><th>المصدر</th><th>وقت الحجز</th></tr></thead><tbody>{list.map(r=><tr key={r.id}><td>#{r.queueNumber??'—'}</td><td>{r.customerName||'زبون مباشر'}</td><td>{shops.find(s=>s.id===r.shopId)?.name||r.shopId}</td><td><Pill value={r.status}/></td><td>{r.source==='walk_in'?'مباشر':'عن بُعد'}</td><td>{fmtDate(r.createdAt)}</td></tr>)}</tbody></table>{!list.length&&<div className="empty">لا توجد سجلات.</div>}</div></>}
function SearchBox({value,onChange,placeholder='ابحث في السجلات…'}){return <div className="search"><Search size={18}/><input value={value} onChange={e=>onChange(e.target.value)} placeholder={placeholder}/></div>}
function Pill({value}){const good=['open','completed','barber'].includes(value);const bad=['closed','cancelled','skipped'].includes(value);return <span className={'pill '+(good?'good':bad?'bad':'neutral')}>{label(value)}</span>}
function Setup(){return <div className="login"><div className="setup"><div className="logo"><Scissors/> BARBERLY</div><h1>إعداد لوحة الإدارة</h1><p>سجّل تطبيق Web في Firebase ثم أضف إعداداته إلى ملف admin/.env. ستجد خطوات الإعداد في admin/README.md.</p></div></div>}
