# Advanced Visualization & Export APIs

This document describes the API specifications for Module 7's visualization data feeds and streaming file exports.

---

## 📊 Visualization Data Feeds

### 1. Correlation Heatmap Data
- **Endpoint**: `GET /api/v1/visuals/heatmap`
- **Output**: Array of coordinate points mapping correlation coefficients.
  ```json
  [
    {"x": "Overs", "y": "Runs", "value": 0.85},
    {"x": "Overs", "y": "Wickets", "value": 0.42}
  ]
  ```

---

### 2. Player Profile Radar Chart
- **Endpoint**: `GET /api/v1/visuals/radar`
- **Output**: Mapped list of metrics and player values.
  ```json
  {
    "metrics": ["Runs", "Strike Rate", "Average", "Wickets", "Catches"],
    "players": [
      {"name": "Virat Kohli", "values": [0.95, 0.82, 0.90, 0.05, 0.70]}
    ]
  }
  ```

---

### 3. Partnership Network Graph
- **Endpoint**: `GET /api/v1/visuals/network`
- **Output**: Nodes and links specifications representing partnerships.
  ```json
  {
    "nodes": [
      {"id": "batsman_1", "label": "Virat Kohli", "type": "player"}
    ],
    "links": [
      {"source": "batsman_1", "target": "batsman_2", "value": 450}
    ]
  }
  ```

---

## 📥 Executive Report Streaming Downloads

### 4. PDF Summary Report
- **Endpoint**: `GET /api/v1/reports/download/pdf`
- **Security**: Access Token required.
- **Output**: Streams binary PDF document (`application/pdf`) generated on-the-fly via ReportLab.

### 5. PowerPoint Presentation Slides Deck
- **Endpoint**: `GET /api/v1/reports/download/pptx`
- **Security**: Access Token required.
- **Output**: Streams binary PowerPoint file (`application/vnd.openxmlformats-officedocument.presentationml.presentation`) generated via python-pptx.
