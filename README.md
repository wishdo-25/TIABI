# TIABI (طيابي)
**Personalized Nutrition, Recipe Discovery, and Local Food-Service Application Developed using The Agile method Scrum**

> *Fourth Year Engineering – Group 2 | Abdelhamid Mehri University – Constantine 2*  
> *Faculty of New Information and Communication Technologies*  
> **Team:** Bouharati Hadil · Djemaa Hiba Selsabil · Menaa Razane · Dehane Oumnia

TIABI (inspired by the Algerian Darija expression *"طيابي"* meaning *"my cooking"*) is a cross-platform mobile application built with **Flutter**, **FastAPI**, and **Supabase**. It helps students, families, and everyday home cooks discover budget- and time-friendly recipes based on ingredients they already have on hand, while connecting customers with local home chefs for custom meal orders.

---

## System Architecture & UML Diagrams
Our system was engineered using a modular, component-based architecture designed to support both our current **v1.0 release** and **Phase 2 extensions**. Full specification details are available in our accompanying report (*Software Requirements and Development Specification – December 2026*).

### 1. Component Architecture
Illustrates the modular boundaries and dependencies across our core implemented components (`UI Frontend`, `Account & Profile`, `Food Ordering`, `Chef Module`, and the `Recipe` package), alongside the architecturally designed `Administration` module.

![System Component Diagram]([documentation/component_diagram.png](https://github.com/wishdo-25/TIABI/blob/main/documentation/diagrams/tiabi_mma_project%20Functional%20Component%20diagram.png))

### 2. Sequence Diagrams
* **Personalized Recipe Generation Flow:** Models how user constraints (`mealType`, `maxBudget`, `maxTime`, `ingredients`) are validated and matched against stored recipes. *(Note: Core ingredient, budget, and time filtering are active in v1.0; automated dietary profile weighting is scheduled for Phase 2).*

![Personalized Recipe Generation Sequence](documentation/recipe_generation_sequence.png)

* **Chef Dish Request Flow:** End-to-end ordering workflow between Customers and Chefs (`[documentation/dish_request_sequence.png](https://github.com/wishdo-25/TIABI/blob/main/documentation/diagrams/Food%20Request%20Sequence%20diagram.png)`).
* **Use-Case & Database Schema (ERD):** Actor interactions and relational PostgreSQL model hosted on Supabase (`[documentation/use_case.png](https://github.com/wishdo-25/TIABI/blob/main/documentation/diagrams/tiabi_mma_project%20Use%20Case%20diagram.png)` & `[documentation/database_schema.png](https://github.com/wishdo-25/TIABI/blob/main/documentation/database_design/TIABI_DB.png)`).

---

## Current Implementation (v1.0)
The following core modules from our Software Requirements Specification are fully implemented and functional:

* **Authentication & Role Management:** Secure user registration, login, session token handling, and role-based access control (Customer vs. Chef) powered by Supabase Auth.
* **Recipe Discovery & Contribution:** Interactive Explore feed with keyword search, meal category filtering (*Breakfast, Lunch, Dinner, Dessert*), and full recipe submission with optional cloud image uploads.
* **Automated Ingredient Parsing & Constraint Search:** Backend service that parses raw ingredient inputs into structured names, quantities, and units, paired with recipe filtering by available ingredients, maximum budget, and preparation time.
* **Chef-to-Customer Marketplace:** Dedicated workflow for chefs to publish homemade dishes, customers to filter dishes by maximum budget and cooking duration, and chefs to review (accept/reject) incoming orders.

---

## Planned Architecture & Future Roadmap (Phase 2)
To maintain a clean, stable v1.0 release, the following features—already modeled in our UML component and use-case diagrams—are scheduled for future sprints:

* **Ingredient Match Percentage & Ranking:** Scoring recipes based on matched vs. missing pantry items and ranking results in descending order.
* **Automated Meal Planner & Nutrition Analytics:** Daily/weekly personalized meal plan generation using stored dietary preferences, calorie/macronutrient tracking, and smart ingredient substitutions.
* **Consolidated Shopping Lists:** Auto-generated grocery lists derived from selected meal plans.
* **Administration & Nutritionist Portals:** Dedicated dashboards for **Administrators** (user verification, ingredient price/nutrition curation, content moderation) and **Nutrition Professionals** (validating nutritional metrics and publishing dietary articles).
* **Enhanced Marketplace & Community:** Offline recipe bookmarking, user ratings and comments, integrated online payments, and live delivery tracking.

---

## Tech Stack & Methodology
* **Frontend:** Flutter & Dart (UI/UX prototyped in Figma)
* **Backend:** Python & FastAPI (RESTful API with Pydantic data validation)
* **Database, Auth & Storage:** Supabase (PostgreSQL, Supabase Auth, Cloud Storage)
* **Methodology & Tools:** Scrum Agile framework managed with Jira and Git/GitHub

---

## Repository Structure
```text
TIABI/
├── backend/          # Python FastAPI REST API, routers, schemas, and parsing services
├── lib/              # Flutter & Dart cross-platform mobile client
├── supabase/         # Database schemas and configuration
├── documentation/    # UML diagrams, ERD, and specification assets
├── test/             # Automated test suites
└── pubspec.yaml      # Flutter dependencies
```

---

## Getting Started

### Prerequisites
* Flutter SDK (`3.x+`)
* Python (`3.10+`)
* A configured Supabase project (`SUPABASE_URL` & `SUPABASE_ANON_KEY`)

### 1. Backend Setup (FastAPI)
```bash
cd backend
pip install -r requirements.txt
uvicorn main:app --reload
```

### 2. Frontend Setup (Flutter)
```bash
flutter pub get
flutter run
```

