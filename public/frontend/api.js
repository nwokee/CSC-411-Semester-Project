const API_BASE = "http://localhost:3000";

const API = {
  token() {
    return localStorage.getItem("medlab_token");
  },

  authHeaders() {
    const h = { "Accept": "application/json" };
    if (this.token()) h["Authorization"] = `Bearer ${this.token()}`;
    return h;
  },

  async handle(res) {
    if (res.status === 401) {
      localStorage.removeItem("medlab_token");
      localStorage.removeItem("medlab_doctor");
      window.location.href = "login.html";
      return {};
    }
    return res.json();
  },

  async get(path) {
    const res = await fetch(`${API_BASE}${path}`, { headers: this.authHeaders() });
    return this.handle(res);
  },

  async post(path, body) {
    const res = await fetch(`${API_BASE}${path}`, {
      method: "POST",
      headers: { ...this.authHeaders(), "Content-Type": "application/json" },
      body: JSON.stringify(body)
    });
    return this.handle(res);
  },

  async patch(path, body) {
    const res = await fetch(`${API_BASE}${path}`, {
      method: "PATCH",
      headers: { ...this.authHeaders(), "Content-Type": "application/json" },
      body: JSON.stringify(body)
    });
    return this.handle(res);
  },

  async download(path) {
    const res = await fetch(`${API_BASE}${path}`, { headers: this.authHeaders() });
    if (res.status === 401) { window.location.href = "login.html"; return; }
    const blob = await res.blob();
    const url  = URL.createObjectURL(blob);
    const a    = document.createElement("a");
    a.href     = url;
    a.download = path.split("/").pop() + ".pdf";
    a.click();
    URL.revokeObjectURL(url);
  },

  currentDoctor() {
    const raw = localStorage.getItem("medlab_doctor");
    return raw ? JSON.parse(raw) : null;
  },

  requireAuth() {
    if (!this.token()) window.location.href = "login.html";
  }
};
