const root = document.documentElement;
type Theme = "light" | "dark";

function setTheme(theme: Theme) {
    root.classList.remove("light", "dark");
    root.classList.add(theme);
    localStorage.setItem("theme", theme);
}

function toggleTheme() {
    const isDark = root.classList.contains("dark");

    root.classList.replace(
        isDark ? "dark" : "light",
        isDark ? "light" : "dark"
    );

    localStorage.setItem("theme", isDark ? "light" : "dark");
}

const savedTheme = localStorage.getItem("theme") as Theme | null;

const initialTheme: Theme =
    savedTheme === "light" || savedTheme === "dark"
        ? savedTheme
        : "dark";

setTheme(initialTheme);

document.getElementById("toggle-theme")?.addEventListener("click", () => {
    toggleTheme()
})