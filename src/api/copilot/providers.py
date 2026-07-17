import abc
import os
from typing import Any, Dict, Optional
from src.utils.logging import logger


class LLMProvider(abc.ABC):
    """
    Abstract base class defining interface for LLM providers.
    """

    @abc.abstractmethod
    def generate(self, prompt: str, system_instruction: Optional[str] = None) -> str:
        """
        Generates text completion based on prompt and system instructions.
        """
        pass


class OpenAIProvider(LLMProvider):
    """
    OpenAI LLM integration.
    """

    def __init__(self, api_key: Optional[str] = None, model: str = "gpt-4-turbo"):
        self.api_key = api_key or os.environ.get("OPENAI_API_KEY")
        self.model = model
        self.client = None
        if self.api_key:
            try:
                import openai
                self.client = openai.OpenAI(api_key=self.api_key)
            except ImportError:
                logger.warning("openai package not installed. Using local mock fallback.")

    def generate(self, prompt: str, system_instruction: Optional[str] = None) -> str:
        if self.client:
            try:
                messages = []
                if system_instruction:
                    messages.append({"role": "system", "content": system_instruction})
                messages.append({"role": "user", "content": prompt})

                response = self.client.chat.completions.create(
                    model=self.model,
                    messages=messages,
                    temperature=0.2
                )
                return response.choices[0].message.content
            except Exception as e:
                logger.error(f"OpenAI completion failed, falling back to mock: {str(e)}")
        
        return MockLLMEngine.generate_mock_response(prompt)


class GeminiProvider(LLMProvider):
    """
    Google Gemini LLM integration.
    """

    def __init__(self, api_key: Optional[str] = None, model: str = "gemini-1.5-pro"):
        self.api_key = api_key or os.environ.get("GEMINI_API_KEY")
        self.model = model
        self.configured = False
        if self.api_key:
            try:
                import google.generativeai as genai
                genai.configure(api_key=self.api_key)
                self.configured = True
            except ImportError:
                logger.warning("google-generativeai package not installed. Using local mock fallback.")

    def generate(self, prompt: str, system_instruction: Optional[str] = None) -> str:
        if self.configured:
            try:
                import google.generativeai as genai
                model = genai.GenerativeModel(
                    model_name=self.model,
                    system_instruction=system_instruction
                )
                response = model.generate_content(prompt)
                return response.text
            except Exception as e:
                logger.error(f"Gemini completion failed, falling back to mock: {str(e)}")
        
        return MockLLMEngine.generate_mock_response(prompt)


class AzureOpenAIProvider(LLMProvider):
    """
    Azure OpenAI LLM integration.
    """

    def __init__(self, api_key: Optional[str] = None, endpoint: Optional[str] = None, deployment: Optional[str] = None):
        self.api_key = api_key or os.environ.get("AZURE_OPENAI_API_KEY")
        self.endpoint = endpoint or os.environ.get("AZURE_OPENAI_ENDPOINT")
        self.deployment = deployment or os.environ.get("AZURE_OPENAI_DEPLOYMENT")
        self.client = None
        if self.api_key and self.endpoint and self.deployment:
            try:
                import openai
                self.client = openai.AzureOpenAI(
                    api_key=self.api_key,
                    api_version="2024-02-15-preview",
                    azure_endpoint=self.endpoint
                )
            except ImportError:
                logger.warning("openai package not installed. Using local mock fallback.")

    def generate(self, prompt: str, system_instruction: Optional[str] = None) -> str:
        if self.client:
            try:
                messages = []
                if system_instruction:
                    messages.append({"role": "system", "content": system_instruction})
                messages.append({"role": "user", "content": prompt})

                response = self.client.chat.completions.create(
                    model=self.deployment,
                    messages=messages,
                    temperature=0.2
                )
                return response.choices[0].message.content
            except Exception as e:
                logger.error(f"Azure OpenAI completion failed, falling back to mock: {str(e)}")
        
        return MockLLMEngine.generate_mock_response(prompt)


class MockLLMEngine:
    """
    Deterministic rule-based mock engine answering queries when API keys are absent.
    """

    @staticmethod
    def generate_mock_response(prompt: str) -> str:
        p_lower = prompt.lower()
        if "compare" in p_lower and "kohli" in p_lower and "rohit" in p_lower:
            return (
                "### Player Comparison: Virat Kohli vs Rohit Sharma\n\n"
                "- **Virat Kohli**: Exquisite consistency index (Average: 38.5, Strike Rate: 130.5). "
                "Strong anchoring capabilities in the powerplay and middle overs.\n"
                "- **Rohit Sharma**: Aggressive style with high boundary % (runs in 4s and 6s). "
                "Particularly dominant in powerplay scoring.\n\n"
                "**Verdict**: Kohli offers anchor stability (higher consistency score), whereas Rohit delivers explosive powerplay starts."
            )
        elif "csk" in p_lower and "chepauk" in p_lower:
            return (
                "### Chennai Super Kings at MA Chidambaram Stadium (Chepauk)\n\n"
                "- **Home Win Rate**: 71.4% (Highly dominant home record)\n"
                "- **Pitch Character**: Spin-friendly rating of 8.5/10. Spinners economy averages 6.80 here.\n"
                "- **Key Tactics**: Bowling first is generally preferred if dew is expected, although defending low totals is a notable CSK specialty at this venue."
            )
        elif "death bowler" in p_lower or "death over" in p_lower:
            return (
                "### Top Death Bowlers Analysis (Overs 15-19)\n\n"
                "1. **Jasprit Bumrah**: Economy: 7.20, Strike Rate: 12.4, Pressure Index: 6.8. (Highly recommended captain pick)\n"
                "2. **Matheesha Pathirana**: Economy: 7.80, Strike Rate: 14.1, Death economy: 7.95."
            )
        elif "orange cap" in p_lower or "most runs" in p_lower:
            return (
                "### Orange Cap Standings & Season Runs Leaderboard\n\n"
                "- **Virat Kohli**: 741 runs (Average: 61.75, Strike Rate: 154.7, Centuries: 1, Fifties: 5)\n"
                "- **Ruturaj Gaikwad**: 583 runs (Average: 53.00, Strike Rate: 141.2)"
            )
        elif "select" in p_lower or "from" in p_lower:
            # Mock SQL query generation
            return "SELECT player_name, total_runs FROM ipl.vw_player_career ORDER BY total_runs DESC LIMIT 1;"
        else:
            return (
                "### IPL Analytics Assistant Response\n\n"
                "Thank you for your question. Here is the summary based on current database filters:\n"
                "- High-performing teams are characterized by high dot-ball percentages in death overs and high boundary ratios in powerplays.\n"
                "Please configure `OPENAI_API_KEY` or `GEMINI_API_KEY` to run live LLM completions."
            )
