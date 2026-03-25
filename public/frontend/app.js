// Shared utilities used across pages

function formatDate(isoString) {
  if (!isoString) return "—";
  return new Date(isoString).toLocaleDateString("en-US", {
    year: "numeric", month: "short", day: "numeric"
  });
}

function formatDateTime(isoString) {
  if (!isoString) return "—";
  return new Date(isoString).toLocaleString("en-US");
}

function statusBadge(status) {
  return `<span class="status ${status}">${status}</span>`;
}

function showAlert(msg) {
  alert(msg);
}
