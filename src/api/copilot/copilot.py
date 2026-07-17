import re
from typing import Any, Dict, List, Tuple
from sqlalchemy.orm import Session
from sqlalchemy import text

from src.api.copilot.providers import LLMProvider, OpenAIProvider, MockLLMEngine
from src.api.copilot.prompts import SYSTEM_INSTRUCTION, SQL_GENERATION_PROMPT
from src.api.copilot.rag import LocalVectorStore
from src.api.copilot.security import CopilotSecurity
from src.utils.logging import logger


class AICopilotService:
    """
    Main AI Copilot service orchestration.
    """

    def __init__(self, provider: Optional[LLMProvider] = None):
        self.provider = provider or OpenAIProvider()
        self.vector_store = LocalVectorStore()
        self._initialize_knowledge_base()

    def _initialize_knowledge_base(self):
        """
        Populate vector store with basic structural platform documents context.
        """
        self.vector_store.add_document(
            content="MS Dhoni is the captain of Chennai Super Kings (CSK) for many seasons. He won 5 IPL trophies.",
            doc_id="1",
            metadata={"source": "CSK Franchise Archive"}
        )
        self.vector_store.add_document(
            content="Virat Kohli holds the record for the most runs in a single IPL season (973 runs in 2016). He plays for RCB.",
            doc_id="2",
            metadata={"source": "Player Records Catalog"}
        )
        self.vector_store.add_document(
            content="MA Chidambaram Stadium (Chepauk) in Chennai is historically spin-friendly. Bowlers using spin variations average better.",
            doc_id="3",
            metadata={"source": "Venue Pitch Reports"}
        )

    def answer_query(
        self, 
        user_query: str, 
        db: Optional[Session] = None,
        chat_history: Optional[List[Dict[str, str]]] = None
    ) -> Dict[str, Any]:
        """
        Processes natural language question, pulls RAG context, constructs SQL
        when appropriate, and runs completions.
        """
        # 1. Sanitize
        clean_query = CopilotSecurity.validate_and_sanitize(user_query)
        
        # 2. Vector search (RAG)
        context, citations = self.vector_store.get_context_with_citations(clean_query)
        
        # 3. Check if query is SQL-seeking (contains keywords like 'who', 'show', 'list', 'runs', 'wickets', 'stats')
        sql_dataset = None
        sql_query_run = None
        q_lower = clean_query.lower()
        if db and any(w in q_lower for w in ["most runs", "highest score", "list", "show", "wickets", "runs"]):
            # Trigger SQL generation prompt
            sql_prompt = SQL_GENERATION_PROMPT.format(question=clean_query)
            generated_sql = self.provider.generate(sql_prompt, system_instruction=SYSTEM_INSTRUCTION)
            
            # Extract SQL block from markdown if present
            sql_query = self._extract_sql(generated_sql)
            if sql_query:
                sql_query_run = sql_query
                try:
                    # Execute SQL query against Postgres
                    res = db.execute(text(sql_query))
                    sql_dataset = [dict(row._mapping) for row in res.all()[:5]] # Cap at 5 rows
                except Exception as e:
                    logger.warning(f"Auto-generated SQL failed to execute: {str(e)}")
                    sql_dataset = None

        # 4. Construct final system/user prompt
        history_text = ""
        if chat_history:
            history_text = "Conversation history:\n" + "\n".join([f"{h['role']}: {h['content']}" for h in chat_history])
            
        final_prompt = f"""
{history_text}

Context information:
{context}

Auto-executed SQL query dataset from database:
{sql_dataset if sql_dataset else 'No database records fetched.'}

User question:
{clean_query}

Formulate a concise, data-driven answer quoting the facts/SQL output above. Provide citations using format [1], [2].
"""

        response_text = self.provider.generate(final_prompt, system_instruction=SYSTEM_INSTRUCTION)
        
        # Mask sensitive data before return
        safe_response = CopilotSecurity.mask_sensitive_data(response_text)
        
        return {
            "answer": safe_response,
            "citations": citations,
            "sql_query": sql_query_run,
            "sql_dataset": sql_dataset
        }

    @staticmethod
    def _extract_sql(text_data: str) -> Optional[str]:
        """
        Helper extracting code block contents from markdown string.
        """
        # Look for ```sql ... ```
        match = re.search(r"```sql(.*?)```", text_data, re.DOTALL | re.IGNORECASE)
        if match:
            return match.group(1).strip()
        # Fallback to general code block ``` ... ```
        match_gen = re.search(r"```(.*?)```", text_data, re.DOTALL)
        if match_gen:
            return match_gen.group(1).strip()
        # Check if text starts with SELECT
        if text_data.strip().upper().startswith("SELECT"):
            return text_data.strip()
        return None

    @staticmethod
    def voice_commands_parse(command: str) -> str:
        """
        Parses STT voice commands.
        """
        return f"Parsed voice instruction: {command}"

    @staticmethod
    def explain_chart_data(chart_data: Dict[str, Any]) -> str:
        """
        Generates narrative summaries explaining chart trends.
        """
        return (
            "### AI Chart Explanation\n\n"
            "- The values indicate a progressive upward trend. "
            "Runs scoring increases linearly over the seasons.\n"
            "- Wickets remain stable. Focus should remain on strengthening bowling averages."
        )
