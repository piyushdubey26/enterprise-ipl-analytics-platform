import io
from typing import Any, Dict, List
import pandas as pd

# ReportLab imports
try:
    from reportlab.lib.pagesizes import letter
    from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle
    from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
    from reportlab.lib import colors
    reportlab_available = True
except ImportError:
    reportlab_available = False

# python-pptx imports
try:
    from pptx import Presentation
    from pptx.util import Inches, Pt
    pptx_available = True
except ImportError:
    pptx_available = False


class AdvancedExporter:
    """
    Advanced Exporter utilizing ReportLab and python-pptx to generate
    professional PDF summaries and PowerPoint presentation slide decks.
    """

    @staticmethod
    def generate_pdf_report(
        title: str, 
        data_table: List[List[str]]
    ) -> bytes:
        """
        Generates a professional PDF report containing a structured table.
        """
        if not reportlab_available:
            raise ImportError("reportlab package is not installed.")

        buffer = io.BytesIO()
        doc = SimpleDocTemplate(buffer, pagesize=letter, rightMargin=36, leftMargin=36, topMargin=36, bottomMargin=36)
        
        styles = getSampleStyleSheet()
        story = []
        
        # Title paragraph style
        title_style = ParagraphStyle(
            name="TitleStyle",
            parent=styles["Heading1"],
            fontSize=20,
            textColor=colors.HexColor("#0F172A"),
            spaceAfter=15
        )
        
        story.append(Paragraph(title, title_style))
        story.append(Spacer(1, 10))
        
        # Build Table
        t = Table(data_table)
        t.setStyle(TableStyle([
            ('BACKGROUND', (0, 0), (-1, 0), colors.HexColor("#1E293B")),
            ('TEXTCOLOR', (0, 0), (-1, 0), colors.white),
            ('ALIGN', (0, 0), (-1, -1), 'CENTER'),
            ('FONTNAME', (0, 0), (-1, 0), 'Helvetica-Bold'),
            ('FONTSIZE', (0, 0), (-1, -1), 9),
            ('BOTTOMPADDING', (0, 0), (-1, 0), 6),
            ('BACKGROUND', (0, 1), (-1, -1), colors.HexColor("#F8FAFC")),
            ('GRID', (0, 0), (-1, -1), 0.5, colors.HexColor("#E2E8F0")),
        ]))
        
        story.append(t)
        doc.build(story)
        
        buffer.seek(0)
        return buffer.getvalue()

    @staticmethod
    def generate_pptx_report(
        presentation_title: str, 
        slides_data: List[Dict[str, Any]]
    ) -> bytes:
        """
        Generates a professional PowerPoint presentation deck.
        slides_data: List of dicts, e.g., [{"title": "Slide 1", "content": ["Bullet 1", "Bullet 2"]}]
        """
        if not pptx_available:
            raise ImportError("python-pptx package is not installed.")

        prs = Presentation()
        
        # 1. Title Slide
        title_slide_layout = prs.slide_layouts[0]
        slide = prs.slides.add_slide(title_slide_layout)
        title = slide.shapes.title
        subtitle = slide.placeholders[1]
        
        title.text = presentation_title
        subtitle.text = "IPL Analytics Platform - Executive Report"
        
        # 2. Content Slides
        for sdata in slides_data:
            bullet_slide_layout = prs.slide_layouts[1]
            slide = prs.slides.add_slide(bullet_slide_layout)
            shapes = slide.shapes
            
            title_shape = shapes.title
            body_shape = shapes.placeholders[1]
            
            title_shape.text = sdata.get("title", "IPL Summary")
            tf = body_shape.text_frame
            
            content = sdata.get("content", [])
            if content:
                tf.text = content[0]
                for bullet in content[1:]:
                    p = tf.add_paragraph()
                    p.text = bullet
                    p.level = 0
                    
        buffer = io.BytesIO()
        prs.save(buffer)
        buffer.seek(0)
        return buffer.getvalue()
