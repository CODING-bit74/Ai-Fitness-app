from app.rag.vector_store import vector_store

async def retrieve_context(query: str, k: int = 3) -> str:
    """
    Retrieves the most relevant knowledge from the vector store based on the query.
    Returns a formatted string of context.
    """
    results = await vector_store.similarity_search(query, k=k)
    
    if not results:
        return "No specific knowledge found in the database. Rely on general AI knowledge."
        
    context_parts = []
    for i, res in enumerate(results):
        text = res.get("text", "")
        source = res.get("source", "Unknown")
        context_parts.append(f"[Source: {source}]\n{text}")
        
    return "\n\n".join(context_parts)
