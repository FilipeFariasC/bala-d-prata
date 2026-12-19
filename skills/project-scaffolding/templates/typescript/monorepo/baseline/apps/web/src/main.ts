import { loadClientConfig } from "./config/env.js";

const root = document.querySelector<HTMLDivElement>("#app");
if (!root) {
  throw new Error("Missing #app root element");
}

const config = loadClientConfig(import.meta.env);
const heading = document.createElement("h1");
heading.textContent = config.VITE_APP_TITLE;
root.append(heading);
