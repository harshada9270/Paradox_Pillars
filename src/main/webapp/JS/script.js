// Theme Toggle

document.addEventListener('DOMContentLoaded', () => {
	const savedTheme = localStorage.getItem('theme') || 'dark';
	applyTheme(savedTheme);

	const themeToggle = document.getElementById('themeToggle');
	if (themeToggle) {
		themeToggle.addEventListener('click', () => {
			const currentTheme = document.documentElement.getAttribute('data-theme') || 'light';
			const newTheme = currentTheme === 'dark' ? 'light' : 'dark';
			applyTheme(newTheme);
			localStorage.setItem('theme', newTheme);
		});
	}
});

function applyTheme(theme) {
	document.documentElement.setAttribute('data-theme', theme);
	document.documentElement.setAttribute('data-bs-theme', theme === 'dark' ? 'dark' : 'light');
	const themeToggle = document.getElementById('themeToggle');
	if (themeToggle) {
		const icon = themeToggle.querySelector('i');
		if (theme === 'dark') {
			icon.className = 'fa-solid fa-sun';
			themeToggle.title = 'Switch to Light Mode';
		} else {
			icon.className = 'fa-solid fa-moon';
			themeToggle.title = 'Switch to Dark Mode';
		}
	}
}