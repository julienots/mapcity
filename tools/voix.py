"""Voix françaises avec Qwen3-TTS (Apache 2.0) sur CPU.
1) VoiceDesign crée une voix par personnage  2) Base clone cette voix pour chaque réplique (timbre stable)."""
import sys,os,torch,soundfile as sf,numpy as np,time
sys.path.insert(0,os.path.dirname(__file__)); from script_voix import V,L
from qwen_tts import Qwen3TTSModel
M="/opt/src/models/"; OUT="/opt/src/voix/"; os.makedirs(OUT+"ref",exist_ok=True); os.makedirs(OUT+"raw",exist_ok=True)
torch.set_num_threads(int(os.environ.get("TH","4")))
REF={"umna":"Je suis plus vieux que la lumière. J'ai vu naître le feu, et je l'ai regardé mourir. Personne ne m'a arrêté.",
"coeur":"Je bats encore, tout doucement. Écoute-moi. Reviens vers moi, et je te rendrai tout ce qu'ils t'ont pris.",
"korvane":"Personne ne sort d'ici ! J'ai fermé cette porte de mes propres mains, et je la garderai jusqu'à la fin !",
"iskara":"La sentence est rendue. Elle est exacte. Elle est définitive. Votre avis n'est pas nécessaire.",
"othmar":"Tout finit par peser. Les montagnes, les mers, les fautes. Moi, je porte. C'est ma peine, et c'est mon rang.",
"vespre":"Trop tard, trop lent, trop triste ! Allez, encore une fois, je te laisse même commencer, c'est cadeau !",
"tanhel":"La cour est ouverte. Que l'accusé se lève. Rien de ce qui est dit ici ne sera oublié, ni pardonné.",
"vhorr":"J'ai faim. J'ai toujours eu faim. Ouvre-toi, laisse-moi entrer, je serai doux, je serai chaud.",
"maelle":"Ici le commandant Kerban. Tenez la ligne, personne ne recule ! On protège ces gens, jusqu'au dernier.",
"villageois":"Je ne comprends pas ce qui se passe. J'étais aux champs, et le ciel est devenu rouge. J'ai peur.",
"villageoise":"S'il vous plaît, dites-nous ce qui se passe. Les enfants sont à la maison, on ne sait plus quoi faire.",
"soldat":"Contact au nord ! Je répète, contact au nord ! Il me faut du renfort, tout de suite !"}
def load(n): return Qwen3TTSModel.from_pretrained(M+n,device_map="cpu",dtype=torch.bfloat16,attn_implementation="sdpa")
want=sys.argv[1:] 
if [q for q in V if not os.path.exists(f"{OUT}ref/{q}.wav")]:
    m=load("VoiceDesign")
    for q,d in V.items():
        f=f"{OUT}ref/{q}.wav"
        if os.path.exists(f): continue
        torch.manual_seed(7); t=time.time()
        w,sr=m.generate_voice_design(text=REF[q],language="French",instruct=d); sf.write(f,w[0],sr); print("ref",q,round(len(w[0])/sr,1),"s en",round(time.time()-t,1),flush=True)
    del m
m=load("Base"); P={}
for i,q,t in L:
    f=f"{OUT}raw/{i}.wav"
    if os.path.exists(f) or (want and i not in want): continue
    if q not in P: P[q]=m.create_voice_clone_prompt(ref_audio=f"{OUT}ref/{q}.wav",ref_text=REF[q])
    s=time.time(); best=None
    for seed in (11,23,37):   # garde-fou : une durée absurde = réplique ratée
        torch.manual_seed(seed); w,sr=m.generate_voice_clone(text=t,language="French",voice_clone_prompt=P[q],max_new_tokens=400)
        d=len(w[0])/sr; exp=len(t)/13+0.8
        if best is None or abs(d-exp)<abs(len(best)/sr-exp): best=w[0]
        if 0.5*exp<d<2.2*exp: break
    sf.write(f,best,sr); print(i,q,round(len(best)/sr,1),"s en",round(time.time()-s,1),flush=True)
