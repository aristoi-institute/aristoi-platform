<script lang="ts">
	import '../app.css';
	import { page } from '$app/stores';

	let { children } = $props();

	// Complexity mode: simple (default) or detailed
	let viewMode = $state<'simple' | 'detailed'>('simple');

	function toggleViewMode() {
		viewMode = viewMode === 'simple' ? 'detailed' : 'simple';
	}

	// Navigation items
	const navItems = [
		{ href: '/', label: 'Home', icon: '🏠' },
		{ href: '/projects', label: 'Projects', icon: '📋' },
		{ href: '/tasks', label: 'My Tasks', icon: '✓' },
		{ href: '/support', label: 'Get Help', icon: '🤝' }
	];
</script>

<svelte:head>
	<title>Aristoi Platform</title>
</svelte:head>

<div class="min-h-screen flex flex-col {viewMode === 'simple' ? 'view-simple' : 'view-detailed'}">
	<!-- Header -->
	<header class="bg-white border-b border-gray-200 sticky top-0 z-40">
		<div class="max-w-6xl mx-auto px-4 sm:px-6">
			<div class="flex items-center justify-between h-16">
				<!-- Logo & Title -->
				<div class="flex items-center gap-3">
					<a href="/" class="flex items-center gap-2 no-underline">
						<img src="/favicon.svg" alt="" class="w-8 h-8" aria-hidden="true" />
						<span class="font-semibold text-lg text-gray-900">Aristoi</span>
						<span class="detail-only text-sm text-gray-500">Platform</span>
					</a>
				</div>

				<!-- Navigation -->
				<nav aria-label="Main navigation">
					<ul class="flex items-center gap-1 sm:gap-2">
						{#each navItems as item}
							<li>
								<a
									href={item.href}
									class="flex items-center gap-2 px-3 py-2 rounded-lg no-underline
									       text-gray-600 hover:bg-gray-100 hover:text-gray-900
									       {$page.url.pathname === item.href ? 'bg-primary-50 text-primary-700' : ''}"
								>
									<span aria-hidden="true">{item.icon}</span>
									<span class="hidden sm:inline">{item.label}</span>
								</a>
							</li>
						{/each}
					</ul>
				</nav>

				<!-- View toggle -->
				<div class="flex items-center gap-2">
					<button
						onclick={toggleViewMode}
						class="btn-ghost text-sm"
						aria-pressed={viewMode === 'detailed'}
					>
						{viewMode === 'simple' ? '📖 More detail' : '📋 Simpler view'}
					</button>
				</div>
			</div>
		</div>
	</header>

	<!-- Main content -->
	<main id="main-content" class="flex-1 py-8" tabindex="-1">
		<div class="max-w-6xl mx-auto px-4 sm:px-6">
			{@render children()}
		</div>
	</main>

	<!-- Footer -->
	<footer class="bg-white border-t border-gray-200 py-6 mt-auto">
		<div class="max-w-6xl mx-auto px-4 sm:px-6">
			<div class="flex flex-col sm:flex-row items-center justify-between gap-4 text-sm text-gray-500">
				<p>
					<span class="font-medium text-gray-700">Aristoi Institute</span>
					<span class="detail-only"> — Cognitive prosthetics for independence and dignity</span>
				</p>
				<p class="flex items-center gap-2">
					<span class="inline-block w-2 h-2 rounded-full bg-amber-400" aria-hidden="true"></span>
					Work in progress — your feedback shapes this
				</p>
			</div>
		</div>
	</footer>
</div>
