# Camera Selection Decision Support System Using WSM Method (Flutter)

This project is a **Decision Support System (DSS)** built with **Flutter** to assist users in selecting the most suitable camera using the **Weighted Sum Model (WSM)** method.

---

## Features

### 1. Camera Data Input

- Input camera brand name
- Rate each criterion using a score from 1 to 5
- Input validation to ensure data completeness

### 2. Dynamic Criteria Management

- Five default (locked) criteria:
  - Price (Cost)
  - Sensor Resolution (Benefit)
  - Video Quality (Benefit)
  - Battery Capacity (Benefit)
  - Camera Weight (Cost)
- Up to five additional custom criteria (maximum total: 10)
- Each criterion includes:
  - Name
  - Weight (1–5)
  - Type (Benefit or Cost)
- Criteria data is stored locally using **SharedPreferences** (no database required)

### 3. WSM Calculation

- Value normalization:
  - Benefit: value / max
  - Cost: min / value
- Weight normalization:
  - weight / total weight
- Formula:

  \[
  S*i = \sum (r*{ij} \times w_j^{normalized})
  \]

### 4. Ranking Results

- Displays camera rankings from best to worst
- Shows normalized preference values (0.xxx format)
- Displays active criteria with weight and type information
- Consistent dark neon-themed user interface

---

## Technologies Used

- Flutter
- Dart
- SharedPreferences (local persistence)
- No backend or external database

---
