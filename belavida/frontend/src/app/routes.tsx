import { createBrowserRouter } from "react-router";
import { Layout } from "./components/Layout";
import { Login } from "./pages/Login";
import { Dashboard } from "./pages/Dashboard";
import { UsersPage } from "./pages/Users";
import { AthletesPage } from "./pages/Athletes";
import { AthleteFormPage } from "./pages/AthleteForm";
import { BillingPage } from "./pages/Billing";
import { SchedulePage } from "./pages/Schedule";
import { EventDetailsPage } from "./pages/EventDetails";
// import { EscaloesPage } from "./pages/Escaloes"; // desativado — escalões geridos no Supabase

export const router = createBrowserRouter([
  {
    path: "/",
    Component: Login,
  },
  {
    path: "/dashboard",
    Component: Layout,
    children: [
      { index: true, Component: Dashboard },
      { path: "users", Component: UsersPage },
      // { path: "escaloes", Component: EscaloesPage }, // desativado
      { path: "athletes", Component: AthletesPage },
      { path: "athletes/new", Component: AthleteFormPage },
      { path: "athletes/:id", Component: AthleteFormPage },
      { path: "billing", Component: BillingPage },
      { path: "schedule", Component: SchedulePage },
      { path: "schedule/:id", Component: EventDetailsPage },
    ],
  },
]);
