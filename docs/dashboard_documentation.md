# Power BI Dashboard: Page Layouts & Specifications

This document outlines the visual structure, layout pages, slicers, and navigation configurations for the Power BI solution.

---

## 📄 Dashboard Pages Specification

### 1. Executive Dashboard (Page 1)
- **Primary Audience**: C-Level Executives, League Directors.
- **KPI Cards**:
  - `Total Matches`: Distinct match counts.
  - `Total Runs`: Aggregate runs.
  - `Total Wickets`: Wicket dismissal counts.
  - `Average Innings Scores`: inn 1 vs inn 2 averages.
  - `Boundary %`: Runs in 4s/6s relative to total.
- **Visuals**:
  - *Line & Clustered Column Chart*: Runs scored vs wickets taken by season.
  - *Donut Chart*: Matches outcomes by win type (chase vs runs defend).
- **Filters/Slicers**: Season (Single Select Dropdown).

---

### 2. Team Analytics (Page 2)
- **Primary Audience**: Franchise Managers, Team Analysts.
- **Visuals**:
  - *Sunburst/Treemap Chart*: Wins by team and match venue city.
  - *Matrix Grid*: Detailed stats (Matches, Wins, Loss, Streak, Run Rate).
  - *Waterfall Chart*: Run Rate contributions YoY.
- **Filters/Slicers**: Team (Multi Select), Season, Venue City.

---

### 3. Player Analytics (Page 3)
- **Primary Audience**: Talent Scouts, Head Coaches.
- **Visuals**:
  - *Radar / Scatter Chart*: Strike Rate vs Average comparison.
  - *Boxplot (Small Multiples)*: Innings scoring distributions of selected players.
- **Filters/Slicers**: Batsman Name, Player Role, Handedness.

---

### 4. Bowling Dashboard (Page 4)
- **Primary Audience**: Bowling Coaches.
- **Visuals**:
  - *Scatter Chart*: Economy Rate vs Total Wickets.
  - *Clustered Column Chart*: Wickets fallen by match phase (Powerplay, Middle, Death overs).
- **Filters/Slicers**: Bowler Name, Bowler Style (Spin vs Pace).

---

### 5. Venue Dashboard (Page 5)
- **Primary Audience**: Match Arbitrators, Captains.
- **Visuals**:
  - *Bar Chart*: Stadium chase success rate.
  - *Scatter Chart*: Average first innings score vs venue difficulty index.
- **Filters/Slicers**: Venue Stadium name, City.

---

### 6. Captain Dashboard (Page 6)
- **Primary Audience**: Captains, Strategists.
- **Visuals**:
  - *Line Chart*: Captain win percentage YoY.
  - *Donut Chart*: Toss wins vs match outcomes.

---

### 7. Season Dashboard (Page 7)
- **Primary Audience**: Broadcast Media, League Organizers.
- **Visuals**:
  - *Card grids*: Orange Cap & Purple Cap winners.
  - *Line Chart*: Run Rate trends YoY.

---

### 8. Fantasy Dashboard (Page 8)
- **Primary Audience**: Fantasy Sports Fans, Auction Bidders.
- **Visuals**:
  - *Scatter Grid*: Auction Price vs Fantasy Points (highlighting high-ROI bargains).
  - *Table*: Optimal Dream XI list.
