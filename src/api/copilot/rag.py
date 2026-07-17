import re
from typing import Any, Dict, List, Tuple


class Document:
    """
    RAG Document representation.
    """

    def __init__(self, content: str, doc_id: str, metadata: Optional[Dict[str, Any]] = None):
        self.content = content
        self.doc_id = doc_id
        self.metadata = metadata or {}


class LocalVectorStore:
    """
    Lightweight, high-performance in-memory RAG vector store using token Jaccard 
    similarity matching to perform semantic search context retrieval with citations.
    """

    def __init__(self):
        self.documents: List[Document] = []

    def add_document(self, content: str, doc_id: str, metadata: Optional[Dict[str, Any]] = None) -> None:
        """
        Appends document context to store.
        """
        self.documents.append(Document(content, doc_id, metadata))

    @staticmethod
    def _tokenize(text: str) -> set:
        """
        Tokenizes and normalizes text string.
        """
        text = text.lower()
        # Extract word tokens
        words = re.findall(r'\b\w+\b', text)
        # Filter stop words
        stop_words = {"the", "a", "an", "and", "or", "but", "in", "on", "at", "for", "with", "is", "of", "to"}
        return {w for w in words if w not in stop_words}

    def semantic_search(self, query: str, top_k: int = 2) -> List[Tuple[Document, float]]:
        """
        Performs similarity search using Jaccard index (Intersection over Union).
        Returns a list of (Document, score) tuples ranked descending.
        """
        query_tokens = self._tokenize(query)
        if not query_tokens:
            return [(doc, 0.0) for doc in self.documents[:top_k]]

        scored_docs = []
        for doc in self.documents:
            doc_tokens = self._tokenize(doc.content)
            intersection = query_tokens.intersection(doc_tokens)
            union = query_tokens.union(doc_tokens)
            
            score = len(intersection) / len(union) if union else 0.0
            scored_docs.append((doc, score))

        # Sort descending by score
        scored_docs.sort(key=lambda x: x[1], reverse=True)
        return scored_docs[:top_k]

    def get_context_with_citations(self, query: str, top_k: int = 2) -> Tuple[str, List[str]]:
        """
        Compiles the top K document contexts and outputs citation metadata.
        """
        results = self.semantic_search(query, top_k=top_k)
        contexts = []
        citations = []
        
        for idx, (doc, score) in enumerate(results, 1):
            if score > 0.0:
                contexts.append(f"Context [{idx}]: {doc.content}")
                source = doc.metadata.get("source", f"Doc-{doc.doc_id}")
                citations.append(f"[{idx}] Source: {source}")
                
        compiled_context = "\n\n".join(contexts) if contexts else "No relevant context found."
        return compiled_context, citations
