var accessToken = context.getVariable("flow.cachedToken");
var refreshToken = context.getVariable("flow.refreshToken");

// Helper
function isValid(v) {
  return v && v !== "" && v !== "null";
}

// 1. If access token exists → use it
if (isValid(accessToken)) {
  context.setVariable("flow.final_token", accessToken);
  context.setVariable("flow.needFetch", false);
  return;
}

// 2. Try refresh token
if (isValid(refreshToken)) {
  context.setVariable("flow.useRefresh", true);
  return;
}

// 3. Fallback to password
context.setVariable("flow.usePassword", true);