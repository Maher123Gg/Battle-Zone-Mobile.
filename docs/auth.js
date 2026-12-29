import {initializeApp} from 'https://www.gstatic.com/firebasejs/11.3.1/firebase-app.js';
import {getAuth,GoogleAuthProvider,FacebookAuthProvider,signInWithPopup,onAuthStateChanged,signOut} from 'https://www.gstatic.com/firebasejs/11.3.1/firebase-auth.js';
import {firebaseConfig} from './firebase-config.js';
const status=document.querySelector('#status'),google=document.querySelector('#google'),facebook=document.querySelector('#facebook'),logout=document.querySelector('#logout');
if(firebaseConfig.apiKey && firebaseConfig.projectId && firebaseConfig.authDomain){
try{const auth=getAuth(initializeApp(firebaseConfig));google.disabled=facebook.disabled=false;
async function login(provider){try{await signInWithPopup(auth,provider)}catch(e){status.textContent='تعذر تسجيل الدخول: '+e.code}}
google.onclick=()=>login(new GoogleAuthProvider());facebook.onclick=()=>login(new FacebookAuthProvider());logout.onclick=()=>signOut(auth);
onAuthStateChanged(auth,user=>{status.textContent=user?'أهلاً '+(user.displayName||'لاعب'):'وضع التدريب';logout.hidden=!user;google.hidden=facebook.hidden=!!user});
}catch(e){status.textContent='إعداد المصادقة غير مكتمل'}}
