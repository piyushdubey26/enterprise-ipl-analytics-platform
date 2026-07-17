# IPL Analytics Platform: Power BI Dashboard

This directory contains resources for importing the database into Microsoft Power BI to build executive-grade, real-time dashboards.

---

## 📁 Directory Structure

```
dashboard/
├── PowerBI.pbix      # Template placeholder for the Power BI project file
├── theme.json        # Custom theme file defining visual colors & styling
├── README.md         # This overview file
└── assets/           # Screen captures and icons
    ├── screenshots/  # Screenshots of dashboard visual layouts
    └── icons/        # Custom visual navigation icons
```

---

## 🚀 Setup Checklist

1. **Database Connection**: Open Power BI Desktop, navigate to **Get Data -> PostgreSQL Database**, and input the server connection configurations (see [PowerBI_setup.md](file:///Users/piyushdubey/.gemini/antigravity/scratch/ipl-analytics-platform/docs/PowerBI_setup.md)).
2. **Apply Theme**: Navigate to **View -> Themes -> Browse for themes** and select [theme.json](file:///Users/piyushdubey/.gemini/antigravity/scratch/ipl-analytics-platform/dashboard/theme.json).
3. **Relationships Mapping**: Verify relationships match the Star Schema layout described in the setup manual.
4. **Load DAX Measures**: Create a blank measures table (`_Measures`) and import all formulas defined in [DAX_documentation.md](file:///Users/piyushdubey/.gemini/antigravity/scratch/ipl-analytics-platform/docs/DAX_documentation.md).
