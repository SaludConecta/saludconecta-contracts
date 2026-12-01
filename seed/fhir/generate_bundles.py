"""Genera los bundles FHIR R4 ficticios de las dos fuentes simuladas.
Uso: python3 generate_bundles.py   (requiere reportlab para los PDF de ejemplo)
Salida: fuente-a.bundle.json, fuente-b.bundle.json
TODOS LOS DATOS SON FICTICIOS."""
import json, base64, io, datetime as dt
from reportlab.lib.pagesizes import A4
from reportlab.pdfgen import canvas

DNI = "urn:pe:dni"; ICD = "http://hl7.org/fhir/sid/icd-10"; LOINC = "http://loinc.org"
SUBST = "urn:saludconecta:substance"; MED = "urn:saludconecta:medication"; DOCID = "urn:saludconecta:document"

def pdf(title, lines):
    buf = io.BytesIO(); c = canvas.Canvas(buf, pagesize=A4)
    c.setFont("Helvetica-Bold", 14); c.drawString(50, 800, title)
    c.setFont("Helvetica", 10); c.drawString(50, 785, "DOCUMENTO FICTICIO - SaludConecta MVP (datos de prueba)")
    y = 760
    for l in lines: c.drawString(50, y, l); y -= 16
    c.showPage(); c.save(); return base64.b64encode(buf.getvalue()).decode()

def patient(pid, dni, given, family, gender, birth):
    return {"resourceType":"Patient","id":pid,"identifier":[{"system":DNI,"value":dni}],
            "name":[{"family":family,"given":[given]}],"gender":gender,"birthDate":birth}
def org(oid, name): return {"resourceType":"Organization","id":oid,"name":name}
def prac(pid, name): return {"resourceType":"Practitioner","id":pid,"name":[{"text":name}]}
def allergy(rid, pat, code, text, crit, prac_, date, reaction):
    return {"resourceType":"AllergyIntolerance","id":rid,"patient":{"reference":f"Patient/{pat}"},
            "clinicalStatus":{"coding":[{"system":"http://terminology.hl7.org/CodeSystem/allergyintolerance-clinical","code":"active"}]},
            "code":{"coding":[{"system":SUBST,"code":code,"display":text}],"text":text},"criticality":crit,
            "recorder":{"reference":f"Practitioner/{prac_}"},"recordedDate":date,
            "reaction":[{"manifestation":[{"text":reaction}]}]}
def condition(rid, pat, code, text, onset, prac_, date):
    return {"resourceType":"Condition","id":rid,"subject":{"reference":f"Patient/{pat}"},
            "clinicalStatus":{"coding":[{"system":"http://terminology.hl7.org/CodeSystem/condition-clinical","code":"active"}]},
            "code":{"coding":[{"system":ICD,"code":code,"display":text}],"text":text},"onsetDateTime":onset,
            "recorder":{"reference":f"Practitioner/{prac_}"},"recordedDate":date}
def med(rid, pat, code, name, subst, dosage, start, prac_):
    codings=[{"system":MED,"code":code,"display":name}]
    if subst: codings.append({"system":SUBST,"code":subst})
    return {"resourceType":"MedicationStatement","id":rid,"status":"active","subject":{"reference":f"Patient/{pat}"},
            "medicationCodeableConcept":{"coding":codings,"text":name},"effectivePeriod":{"start":start},
            "informationSource":{"reference":f"Practitioner/{prac_}"},"dosage":[{"text":dosage}]}
def obs(rid, pat, code, display, value, unit, low, high, interp, when, prac_):
    return {"resourceType":"Observation","id":rid,"status":"final","subject":{"reference":f"Patient/{pat}"},
            "code":{"coding":[{"system":LOINC,"code":code,"display":display}],"text":display},
            "valueQuantity":{"value":value,"unit":unit},"referenceRange":[{"low":{"value":low,"unit":unit},"high":{"value":high,"unit":unit}}],
            "interpretation":[{"coding":[{"system":"http://terminology.hl7.org/CodeSystem/v3-ObservationInterpretation","code":interp}]}],
            "effectiveDateTime":when,"performer":[{"reference":f"Practitioner/{prac_}"}]}
def enc(rid, pat, cls, when, reason, prac_, org_):
    return {"resourceType":"Encounter","id":rid,"status":"finished","subject":{"reference":f"Patient/{pat}"},
            "class":{"system":"http://terminology.hl7.org/CodeSystem/v3-ActCode","code":cls},"period":{"start":when},
            "reasonCode":[{"text":reason}],"participant":[{"individual":{"reference":f"Practitioner/{prac_}","display":None}}],
            "serviceProvider":{"reference":f"Organization/{org_}"}}
def doc(rid, pat, docid, typ, title, when, prac_, org_, lines, relates=None):
    t = {"DISCHARGE":{"system":LOINC,"code":"18842-5","display":"Discharge summary"},
         "REFERRAL":{"system":LOINC,"code":"57133-1","display":"Referral note"},
         "COUNTER":{"system":"urn:saludconecta:doc-type","code":"counter-referral","display":"Contrarreferencia"}}[typ]
    r = {"resourceType":"DocumentReference","id":rid,"status":"current","masterIdentifier":{"system":DOCID,"value":docid},
         "type":{"coding":[t]},"subject":{"reference":f"Patient/{pat}"},"date":when,"description":title,
         "author":[{"reference":f"Practitioner/{prac_}"}],"custodian":{"reference":f"Organization/{org_}"},
         "content":[{"attachment":{"contentType":"application/pdf","title":title,"data":pdf(title, lines)}}]}
    if relates: r["relatesTo"]=[{"code":"appends","target":{"identifier":{"system":DOCID,"value":relates}}}]
    return r

def bundle(resources):
    return {"resourceType":"Bundle","type":"transaction","entry":[
        {"resource":{k:v for k,v in r.items()},"request":{"method":"PUT","url":f"{r['resourceType']}/{r['id']}"}} for r in resources]}

# ---------- Fuente A: C.S. Santa Rosa (primer nivel) ----------
A = [org("cs-santa-rosa","C.S. Santa Rosa"), prac("dr-mendoza","Luis Mendoza"), prac("lic-torres","Carmen Torres"),
     patient("rosa","70000001","Rosa","Huamán","female","1974-03-15"),
     patient("pedro","70000002","Pedro","Ramos","male","1988-07-02"),
     allergy("a-rosa-penicilina","rosa","penicillin","Penicilina","high","dr-mendoza","2025-02-10","Urticaria"),
     condition("c-rosa-dm2","rosa","E11","Diabetes mellitus tipo 2","2019-05-20","dr-mendoza","2019-05-20"),
     condition("c-rosa-hta","rosa","I10","Hipertensión esencial","2021-08-11","dr-mendoza","2021-08-11"),
     med("m-rosa-metformina","rosa","metformin-850","Metformina 850 mg",None,"1 tableta cada 12 horas","2019-05-20","dr-mendoza"),
     med("m-rosa-enalapril","rosa","enalapril-10","Enalapril 10 mg",None,"1 tableta al día","2021-08-11","dr-mendoza"),
     obs("o-rosa-glu-1","rosa","2345-7","Glucosa",182,"mg/dL",70,100,"H","2026-04-12T08:30:00-05:00","lic-torres"),
     obs("o-rosa-glu-2","rosa","2345-7","Glucosa",165,"mg/dL",70,100,"H","2026-07-15T08:10:00-05:00","lic-torres"),
     obs("o-rosa-hba1c-1","rosa","4548-4","Hemoglobina A1c",8.4,"%",4,5.6,"H","2026-04-12T08:30:00-05:00","lic-torres"),
     obs("o-rosa-pas-1","rosa","8480-6","Presión arterial sistólica",148,"mm[Hg]",90,130,"H","2026-07-15T08:00:00-05:00","lic-torres"),
     enc("e-rosa-1","rosa","AMB","2026-04-12T08:00:00-05:00","Control de diabetes","dr-mendoza","cs-santa-rosa"),
     enc("e-rosa-2","rosa","AMB","2026-07-15T08:00:00-05:00","Control de presión arterial","dr-mendoza","cs-santa-rosa"),
     doc("d-rosa-ref-1","rosa","REF-2026-0001","REFERRAL","Referencia a Endocrinología - Hospital Regional","2026-09-02T10:00:00-05:00",
         "dr-mendoza","cs-santa-rosa",["Paciente: Rosa Huamán (DNI 70000001) - FICTICIO","Motivo: diabetes mal controlada (HbA1c 8.4 %)",
         "Destino: Hospital Regional - Endocrinología","Médico: Luis Mendoza"]),
     # Pedro: caso sin inconsistencias
     condition("c-pedro-asma","pedro","J45","Asma","2015-01-10","dr-mendoza","2015-01-10"),
     med("m-pedro-salbutamol","pedro","salbutamol-inh","Salbutamol inhalador",None,"2 inhalaciones si hay crisis","2015-01-10","dr-mendoza"),
     obs("o-pedro-hb-1","pedro","718-7","Hemoglobina",14.8,"g/dL",13.5,17.5,"N","2026-06-03T09:00:00-05:00","lic-torres"),
     enc("e-pedro-1","pedro","AMB","2026-06-03T09:00:00-05:00","Control de asma","dr-mendoza","cs-santa-rosa"),
]
# ---------- Fuente B: Hospital Regional (segundo/tercer nivel) ----------
B = [org("hospital-regional","Hospital Regional"), prac("dra-salas","Ana Salas"), prac("dr-vega","Martín Vega"),
     patient("rosa","70000001","Rosa","Huamán","female","1974-03-15"),
     patient("jorge","70000003","Jorge","Quispe","male","1959-11-23"),
     # Rosa: R1 (amoxicilina contiene penicilina), R2 (DM2 duplicada), R3 (metformina duplicada), R4 (glucosa crítica)
     condition("c-rosa-dm2-h","rosa","E11","Diabetes mellitus tipo 2","2019-06-01","dra-salas","2026-09-20"),
     med("m-rosa-metformina-h","rosa","metformin-850","Metformina 850 mg",None,"1 tableta cada 12 horas","2026-09-20","dra-salas"),
     med("m-rosa-amoxicilina","rosa","amoxicillin-500","Amoxicilina 500 mg","penicillin","1 cápsula cada 8 horas por 7 días","2026-11-25","dr-vega"),
     obs("o-rosa-glu-3","rosa","2345-7","Glucosa",210,"mg/dL",70,100,"H","2026-09-20T07:45:00-05:00","dra-salas"),
     obs("o-rosa-glu-4","rosa","2345-7","Glucosa",420,"mg/dL",70,100,"HH","2026-11-25T22:10:00-05:00","dr-vega"),
     obs("o-rosa-hba1c-2","rosa","4548-4","Hemoglobina A1c",7.6,"%",4,5.6,"H","2026-09-20T07:45:00-05:00","dra-salas"),
     obs("o-rosa-crea-1","rosa","2160-0","Creatinina",0.9,"mg/dL",0.5,1.1,"N","2026-09-20T07:45:00-05:00","dra-salas"),
     enc("e-rosa-3","rosa","AMB","2026-09-20T07:30:00-05:00","Consulta de Endocrinología (referida)","dra-salas","hospital-regional"),
     enc("e-rosa-4","rosa","EMER","2026-11-25T21:50:00-05:00","Hiperglucemia","dr-vega","hospital-regional"),
     doc("d-rosa-contra-1","rosa","CREF-2026-0001","COUNTER","Contrarreferencia de Endocrinología","2026-09-20T12:00:00-05:00",
         "dra-salas","hospital-regional",["Paciente: Rosa Huamán (DNI 70000001) - FICTICIO","Atendida en Endocrinología.",
         "Indicación: continuar metformina y control en 3 meses en C.S. Santa Rosa."],relates="REF-2026-0001"),
     doc("d-rosa-epi-1","rosa","EPI-2026-0001","DISCHARGE","Epicrisis - Emergencia por hiperglucemia","2026-11-26T18:00:00-05:00",
         "dr-vega","hospital-regional",["Paciente: Rosa Huamán (DNI 70000001) - FICTICIO","Ingreso: 25/11/2026 por hiperglucemia (420 mg/dL).",
         "Alta: 26/11/2026 estable. Control ambulatorio."]),
     # Jorge: sin cuenta; caso de acceso de emergencia
     allergy("a-jorge-aines","jorge","nsaid","AINEs (antiinflamatorios)","high","dr-vega","2024-03-03","Broncoespasmo"),
     condition("c-jorge-icc","jorge","I50","Insuficiencia cardiaca","2022-10-10","dr-vega","2022-10-10"),
     med("m-jorge-furosemida","jorge","furosemide-40","Furosemida 40 mg",None,"1 tableta al día","2022-10-10","dr-vega"),
     obs("o-jorge-crea-1","jorge","2160-0","Creatinina",1.6,"mg/dL",0.7,1.3,"H","2026-10-02T10:00:00-05:00","dr-vega"),
     enc("e-jorge-1","jorge","IMP","2026-10-01T15:00:00-05:00","Descompensación de insuficiencia cardiaca","dr-vega","hospital-regional"),
]
for name, res in (("fuente-a", A), ("fuente-b", B)):
    for r in res:  # quitar display None
        for p in r.get("participant", []): p["individual"].pop("display", None)
    json.dump(bundle(res), open(f"{name}.bundle.json","w"), ensure_ascii=False, indent=2)
    print(name, len(res), "recursos")
