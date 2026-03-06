import faiss
import numpy as np
import pickle
import os
from app.services.openai_service import generate_embedding

VECTOR_STORE_PATH = "faiss_index.bin"
METADATA_PATH = "faiss_metadata.pkl"
EMBEDDING_DIM = 1536 # OpenAI text-embedding-3-small dimension

class FAISSVectorStore:
    def __init__(self):
        if os.path.exists(VECTOR_STORE_PATH) and os.path.exists(METADATA_PATH):
            self.index = faiss.read_index(VECTOR_STORE_PATH)
            with open(METADATA_PATH, "rb") as f:
                self.metadata = pickle.load(f)
        else:
            self.index = faiss.IndexFlatL2(EMBEDDING_DIM)
            self.metadata = []

    def save(self):
        faiss.write_index(self.index, VECTOR_STORE_PATH)
        with open(METADATA_PATH, "wb") as f:
            pickle.dump(self.metadata, f)

    async def add_texts(self, texts: list[str], metadatas: list[dict]):
        import asyncio
        embeddings = await asyncio.gather(*(generate_embedding(text) for text in texts))
        
        embeddings_np = np.array(embeddings).astype("float32")
        self.index.add(embeddings_np)
        
        self.metadata.extend([{"text": text, **meta} for text, meta in zip(texts, metadatas)])
        self.save()

    async def similarity_search(self, query: str, k: int = 3) -> list[dict]:
        if self.index.ntotal == 0:
            return []
            
        query_embedding = await generate_embedding(query)
        query_np = np.array([query_embedding]).astype("float32")
        
        distances, indices = self.index.search(query_np, k)
        
        results = []
        for idx in indices[0]:
            if idx != -1 and idx < len(self.metadata):
                results.append(self.metadata[idx])
                
        return results

# Singleton instance
vector_store = FAISSVectorStore()
