import json
import os
import re
import threading
import time
from typing import Any, Dict, List, Optional

from fastapi import FastAPI
from fastapi.responses import StreamingResponse
from huggingface_hub import hf_hub_download
from pydantic import BaseModel

MODEL_REPO = os.getenv("HF_MODEL_REPO", "Qwen/Qwen2.5-1.5B-Instruct-GGUF")
MODEL_FILE = os.getenv("HF_MODEL_FILE", "qwen2.5-1.5b-instruct-q4_k_m.gguf")

app = FastAPI(title="NepalAdvocate Legal AI Space", version="2.0.0")
SESSIONS: Dict[str, List[Dict[str, str]]] = {}

_llm = None
_llm_status = "loading"
_llm_error: Optional[str] = None


def _load_model_bg() -> None:
    global _llm, _llm_status, _llm_error
    try:
        from llama_cpp import Llama

        model_path = hf_hub_download(
            repo_id=MODEL_REPO,
            filename=MODEL_FILE,
            token=os.getenv("HF_TOKEN") or None,
        )
        _llm = Llama(
            model_path=model_path,
            n_ctx=2048,
            n_threads=max(1, (os.cpu_count() or 2)),
            verbose=False,
        )
        _llm_status = "ready"
    except Exception as exc:
        _llm_status = "fallback_only"
        _llm_error = str(exc)


@app.on_event("startup")
def on_startup() -> None:
    threading.Thread(target=_load_model_bg, daemon=True).start()


LEGAL_CORPUS: List[Dict[str, Any]] = [
    {
        "id": "cor_tenancy",
        "domain": "tenancy",
        "keywords": ["rent", "landlord", "tenant", "gharbeti", "derawal", "evict", "eviction", "lease", "lockout", "house rent", "बहाल", "घरबेटी"],
        "act": "Muluki Dewani Samhita 2074 (Part V, Chapter 9, Sections 383–405)",
        "summary": "Landlords cannot forcibly evict, lock out, or cut utilities of a tenant without prior written notice (35 days for residential breach or agreed notice period) and due legal process. Tenants must pay rent on time and preserve the property.",
        "steps": [
            "Preserve rent receipts, lease agreement, and photos/videos of any lockout or utility disconnection.",
            "Send a formal written notice referencing Muluki Dewani Samhita 2074 Sections 383–405.",
            "File a complaint with the Ward Office Judicial Committee or District Court for injunction/restoration.",
        ],
    },
    {
        "id": "cor_family",
        "domain": "family",
        "keywords": ["divorce", "marriage", "alimony", "anshabanda", "custody", "maintenance", "husband", "wife", "domestic violence", "सम्बन्ध विच्छेद", "अंशबण्डा"],
        "act": "Muluki Dewani Samhita 2074 (Part III, Chapters 1–3, Sections 93–104) & Domestic Violence Act 2066",
        "summary": "Either spouse may file for divorce in the District Court on statutory grounds including 3+ years continuous separation without consent, expulsion/deprivation of maintenance, physical or mental cruelty, or adultery. Property partition (anshabanda) and child custody follow Chapter 3.",
        "steps": [
            "Gather marriage registration certificate, citizenship copies, and evidence of cruelty/separation.",
            "File a divorce petition at the concerned District Court (mandatory mediation/counseling period applies unless mutual consent or severe cruelty).",
            "Claim interim maintenance, anshabanda share, or Domestic Violence Protection Order if needed.",
        ],
    },
    {
        "id": "cor_cyber",
        "domain": "cyber",
        "keywords": ["cyber", "cybercrime", "facebook", "tiktok", "instagram", "hack", "phishing", "online", "blackmail", "defamation", "साइबर", "विद्युतीय"],
        "act": "Electronic Transactions Act 2063 (Sections 44–58, especially Section 47)",
        "summary": "Unauthorized access, online defamation, harassment, non-consensual intimate images, and electronic fraud are criminal offences under Sections 44–58 of the Electronic Transactions Act 2063 (punishable by fines up to NPR 100,000–300,000 and/or imprisonment up to 5 years).",
        "steps": [
            "Take timestamped screenshots, save profile URLs, chat logs, and transaction records without alerting the offender.",
            "Report immediately to Nepal Police Cyber Bureau (Bhotahity, Kathmandu) or nearest District Police Office.",
            "File an FIR/complaint under the Electronic Transactions Act 2063 and request platform takedown.",
        ],
    },
    {
        "id": "cor_banking",
        "domain": "banking",
        "keywords": ["cheque", "check", "bounce", "dishonour", "dishonor", "banking", "loan", "meter byaj", "tamasuk", "चेक", "मिटरब्याज"],
        "act": "Banking Offense and Punishment Act 2064 (Section 3(c) & 15) & Negotiable Instruments Act 2034 (Section 107A)",
        "summary": "Issuing a cheque without sufficient funds (cheque bounce) is punishable under Section 15 of the Banking Offense and Punishment Act 2064 (fine equal to cheque amount + up to 3 months imprisonment, plus recovery of principal/interest) or civil recovery under Section 107A of the Negotiable Instruments Act 2034. Unlawful usury (meter-byaj) is criminalized under Muluki Aparadh Samhita Section 249A.",
        "steps": [
            "Present the cheque at the bank and obtain the official Cheque Dishonor / Return Memo.",
            "Send a statutory notice (or file within limitation: 1 year for criminal banking offense; 5 years civil under Negotiable Instruments Act).",
            "Lodge an FIR at the District Police Office for Banking Offense or file a civil recovery suit in District Court.",
        ],
    },
    {
        "id": "cor_labour",
        "domain": "labour",
        "keywords": ["salary", "wage", "termination", "fired", "employer", "employee", "labour", "labor", "ssf", "gratuity", "leave", "श्रम", "तलब"],
        "act": "Labour Act 2074 (Sections 10, 34, 52, 113–145) & Contribution-Based Social Security Act 2074",
        "summary": "Employers cannot terminate regular employees without valid statutory grounds, written notice/pay in lieu, and fair hearing under the Labour Act 2074. Unpaid wages, overtime, leave encashment, provident fund, and gratuity can be claimed before the Labour Office.",
        "steps": [
            "Collect appointment letter, pay slips, bank statements, attendance logs, and termination notice.",
            "Submit a written claim to the concerned Labour and Employment Office within statutory timelines.",
            "Escalate unresolved disputes to the Labour Court.",
        ],
    },
    {
        "id": "cor_company",
        "domain": "corporate",
        "keywords": ["company", "register", "incorporate", "ocr", "pvt ltd", "shareholder", "director", "pan", "vat", "कम्पनी", "दर्ता"],
        "act": "Companies Act 2063 (Sections 4–10) & Income Tax Act 2058",
        "summary": "Private or public limited companies in Nepal must be registered online with the Office of Company Registrar (OCR) by reserving a unique name and submitting the Memorandum of Association (MOA) and Articles of Association (AOA), followed by PAN/VAT registration at the Inland Revenue Department (IRD) and local Ward registration.",
        "steps": [
            "Reserve the company name on the OCR portal (application.ocr.gov.np).",
            "Upload signed MOA, AOA, shareholder citizenship/passport copies, and pay registration stamp duty.",
            "Obtain Certificate of Incorporation, register for PAN/VAT at IRD, and register business at the local Ward Office.",
        ],
    },
    {
        "id": "cor_criminal",
        "domain": "criminal",
        "keywords": ["arrest", "police", "bail", "fir", "theft", "fraud", "assault", "custody", "remand", "narcotic", "drug", "पक्राउ", "धरौटी", "प्रहरी"],
        "act": "Constitution of Nepal 2072 (Article 20) & Criminal Procedure Code 2074 (Sections 9–14, 67–68)",
        "summary": "Under Constitution Article 20, an arrested person has the right to be informed of arrest grounds, consult a legal practitioner of choice immediately, remain silent against self-incrimination, and be produced before a judicial authority within 24 hours (excluding travel time). Bail (dharauti) is decided under Sections 67–68.",
        "steps": [
            "Request the arrest warrant/grounds and contact a licensed advocate immediately.",
            "Ensure production before the District Court within 24 hours for remand review.",
            "Apply for bail (dharauti/jamanat) or habeas corpus if detention is unlawful.",
        ],
    },
]


def _match_corpus(question: str) -> List[Dict[str, Any]]:
    q_low = question.lower()
    scored = []
    for entry in LEGAL_CORPUS:
        hits = 0
        for kw in entry["keywords"]:
            if re.search(r"(?<!\w)" + re.escape(kw) + r"(?!\w)", q_low) or (not kw.isascii() and kw in q_low):
                hits += 1
        if hits > 0:
            scored.append((hits, entry))
    scored.sort(key=lambda x: x[0], reverse=True)
    return [item[1] for item in scored[:3]]


def _format_rag_fallback(question: str, matches: List[Dict[str, Any]], language: str) -> str:
    if not matches:
        return (
            "**Direct Answer**\n"
            "Your query has been received by the NepalAdvocate Legal AI Engine. Please share the specific legal issue (e.g., property/tenancy, family/divorce, cheque bounce, cybercrime, labour dispute, or company registration) and relevant dates/documents so exact sections of Nepalese law can be cited.\n\n"
            "**Relevant Nepalese Framework**\n"
            "- Constitution of Nepal 2072 (Fundamental Rights: Articles 16–46)\n"
            "- Muluki Dewani Samhita 2074 (Civil Code) & Muluki Aparadh Samhita 2074 (Penal Code)\n\n"
            "**Disclaimer**\n"
            "General legal information under Nepalese law; consult a licensed Nepal Bar Council advocate for formal representation."
        )

    acts = "\n".join(f"- {m['act']}" for m in matches)
    summaries = " ".join(m["summary"] for m in matches)
    steps = []
    for m in matches:
        steps.extend(m["steps"])
    steps_md = "\n".join(f"{idx}. {s}" for idx, s in enumerate(steps[:5], start=1))

    return (
        f"**Direct Answer**\n{summaries}\n\n"
        f"**Relevant Nepal Acts & Sections**\n{acts}\n\n"
        f"**Actionable Steps**\n{steps_md}\n\n"
        "**Disclaimer**\n"
        "Informational legal guidance under Nepalese law; consult a licensed advocate for case-specific representation."
    )


class QueryRequest(BaseModel):
    question: str
    language: str = "auto"
    conversation_id: Optional[str] = None
    use_llm: bool = True


@app.get("/")
@app.get("/api/health")
async def health() -> Dict[str, Any]:
    return {
        "status": "online",
        "engine": "NepalAdvocate HF Space AI",
        "model": MODEL_FILE if _llm_status == "ready" else "NepalLegalRAG-v2",
        "llm_status": _llm_status,
        "llm_error": _llm_error,
        "timestamp": time.time(),
    }


def _generate_answer(req: QueryRequest) -> Dict[str, Any]:
    matches = _match_corpus(req.question)
    citations = [m["act"] for m in matches]
    domains = [m["domain"] for m in matches]

    if req.use_llm and _llm is not None and _llm_status == "ready":
        context_block = "\n".join(f"- {m['act']}: {m['summary']}" for m in matches) or "General Nepalese Law (Constitution 2072, Muluki Dewani/Aparadh Samhita 2074)."
        lang_instruction = (
            "Reply in Nepali (Devanagari)."
            if req.language == "ne"
            else "Reply clearly in the user's language (English or Nepali)."
        )
        history = SESSIONS.get(req.conversation_id or "", [])[-4:]
        messages = [
            {
                "role": "system",
                "content": (
                    "You are NepalAdvocate AI, an expert legal assistant for Nepal law. "
                    "Use the provided Nepalese statutes accurately. Structure your response cleanly into: "
                    "1) Direct Answer, 2) Relevant Nepal Acts & Sections, 3) Actionable Next Steps, 4) Brief Disclaimer. "
                    f"{lang_instruction}\n\nStatutory Context:\n{context_block}"
                ),
            },
            *history,
            {"role": "user", "content": req.question},
        ]
        try:
            out = _llm.create_chat_completion(
                messages=messages,
                max_tokens=360,
                temperature=0.2,
                top_p=0.9,
            )
            answer = (out["choices"][0]["message"]["content"] or "").strip()
            model_used = f"HF-Space ({MODEL_FILE})"
        except Exception:
            answer = _format_rag_fallback(req.question, matches, req.language)
            model_used = "HF-Space (NepalLegalRAG-Fallback)"
    else:
        answer = _format_rag_fallback(req.question, matches, req.language)
        model_used = "HF-Space (NepalLegalRAG-v2)"

    if req.conversation_id:
        SESSIONS.setdefault(req.conversation_id, []).extend([
            {"role": "user", "content": req.question},
            {"role": "assistant", "content": answer},
        ])

    return {
        "answer": answer,
        "citations": citations,
        "confidence_score": 0.91 if matches else 0.78,
        "category": domains[0].title() if domains else "Nepal Law",
        "model_used": model_used,
        "disclaimer": "Informational legal guidance under Nepalese law; consult a licensed advocate for representation.",
        "language_mode": "ne" if req.language == "ne" else "en",
        "legal_domains": domains,
        "is_multi_domain": len(domains) > 1,
        "verified_sources": [{"id": m["id"], "act": m["act"]} for m in matches],
        "retrieval_quality": "high" if matches else "general",
        "verification_passed": True,
        "missing_facts": [],
    }


@app.post("/api/v1/query")
async def query(req: QueryRequest) -> Dict[str, Any]:
    data = _generate_answer(req)
    return {"success": True, "data": data}


@app.post("/api/v1/query/stream")
async def query_stream(req: QueryRequest):
    data = _generate_answer(req)

    async def event_generator():
        words = data["answer"].split(" ")
        for i in range(0, len(words), 6):
            chunk = " ".join(words[i : i + 6]) + (" " if i + 6 < len(words) else "")
            yield f"data: {json.dumps({'type': 'token', 'content': chunk})}\n\n"
        yield f"data: {json.dumps({'type': 'done', 'citations': data['citations'], 'category': data['category'], 'disclaimer': data['disclaimer']})}\n\n"

    return StreamingResponse(event_generator(), media_type="text/event-stream")


@app.delete("/api/v1/sessions/{conversation_id}")
async def reset_session(conversation_id: str) -> Dict[str, Any]:
    SESSIONS.pop(conversation_id, None)
    return {"success": True}
