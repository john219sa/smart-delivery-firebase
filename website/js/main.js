// ===== الإعدادات: عدّل هنا بس =====
const APK_DOWNLOAD_URL = "https://github.com/john219sa/waslet-downloads/releases/download/v1.0.0/app-arm64-v8a-release.apk";        // رابط الـ APK العام (GitHub Releases)
const RESTAURANT_SIGNUP_URL = "";   // فورم أو واتساب لتسجيل المطاعم
const DRIVER_SIGNUP_URL = "";       // فورم أو واتساب لتسجيل السائقين
// ==================================

const toast = document.querySelector(".toast");
let toastTimer;

function showMessage(text) {
  toast.textContent = text;
  toast.classList.add("show");
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => toast.classList.remove("show"), 4000);
}

// أزرار التحميل
document.querySelectorAll("[data-download]").forEach((link) => {
  if (APK_DOWNLOAD_URL) {
    link.href = APK_DOWNLOAD_URL;
  } else {
    link.addEventListener("click", () => showMessage("رابط التحميل لسه مش متاح، هيتوفر قريب."));
  }
});

// أزرار التسجيل
const signupLinks = { restaurant: RESTAURANT_SIGNUP_URL, driver: DRIVER_SIGNUP_URL };
document.querySelectorAll("[data-signup]").forEach((button) => {
  button.addEventListener("click", () => {
    const url = signupLinks[button.dataset.signup];
    if (url) window.location.href = url;
    else showMessage("التسجيل لسه مش متاح، هيتوفر قريب.");
  });
});

// قائمة الموبايل
const menuButton = document.querySelector(".menu-btn");
const nav = document.querySelector(".nav");

function setMenu(open) {
  nav.classList.toggle("open", open);
  menuButton.setAttribute("aria-expanded", String(open));
}

menuButton.addEventListener("click", () => setMenu(!nav.classList.contains("open")));
nav.addEventListener("click", (event) => { if (event.target.closest("a")) setMenu(false); });
document.addEventListener("keydown", (event) => { if (event.key === "Escape") setMenu(false); });

// لو صورة ناقصة، اعرض مكانها اسم الملف
document.querySelectorAll("img[data-shot]").forEach((img) => {
  const markMissing = () => {
    img.parentElement.classList.add("missing");
    img.remove();
  };
  if (img.complete && img.naturalWidth === 0) markMissing();
  else img.addEventListener("error", markMissing);
});

// ظهور تدريجي
if ("IntersectionObserver" in window) {
  document.documentElement.classList.add("js");
  const observer = new IntersectionObserver((entries) => {
    entries.forEach((entry) => {
      if (entry.isIntersecting) {
        entry.target.classList.add("visible");
        observer.unobserve(entry.target);
      }
    });
  }, { threshold: 0.1 });
  document.querySelectorAll(".reveal").forEach((el) => observer.observe(el));
}
