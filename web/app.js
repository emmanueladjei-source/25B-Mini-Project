document.addEventListener('DOMContentLoaded', () => {
  const app = document.getElementById('app');
  const p = document.createElement('p');
  p.textContent = "Hello from the custom AMI! Time: " + new Date().toLocaleString();
  app.appendChild(p);
});
