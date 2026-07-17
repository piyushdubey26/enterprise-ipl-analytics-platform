# RAG Semantic Search Vector Pipeline

This document describes the design and algorithm of the local RAG pipeline implemented in `src/api/copilot/rag.py`.

---

## 🧮 Jaccard Similarity Algorithm

To prevent heavy binary dependencies (such as SQLite-based Vector extensions or C++ compiled stores) which frequently cause installation failures in locked test systems, the vector store uses **Token-based Jaccard Similarity** (Intersection over Union) matching:

### 1. Tokenization & Normalization
Incoming queries and documents are normalized:
1. Converted to lowercase.
2. Words are extracted using regex: `\b\w+\b`.
3. Stopwords are filtered out (e.g. `the`, `and`, `with`, `is`, `of`).

### 2. Jaccard Coefficient calculation
For query token set \(Q\) and document token set \(D\), similarity score is:
\[J(Q, D) = \frac{|Q \cap D|}{|Q \cup D|}\]
- A score of **1.00** indicates perfect token correlation.
- Documents are sorted descending, returning the top \(K\) context slices.

---

## 📄 Context Injection & Citation Indexing

- **Context Injection**: Retrieved document snippets are formatted as `Context [Idx]: ...` and injected into the LLM prompt.
- **Citations**: The document metadata contains source indexes (e.g. `source: CSK Franchise Archive`). These are exposed in the JSON response payload, matching citations reference tags `[1]`, `[2]` placed in the generated answer text.
