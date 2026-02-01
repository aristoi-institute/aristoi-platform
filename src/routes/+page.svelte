<script lang="ts">
	// Sample data - will come from database later
	const projects = [
		{
			id: 'project-0',
			name: 'Inclusive Governance',
			shortName: 'Project 0',
			status: 'active',
			phase: 'Foundation',
			summary: 'Building this platform and enabling board participation',
			description: 'The first project: creating governance scaffolding that enables full participation for board members with IDD. This platform is being built as part of this project.',
			recentActivity: 'Architecture decisions documented',
			people: ['Rob', 'Advisors', 'You']
		},
		{
			id: 'project-1',
			name: 'IDD & AI Usage Study',
			shortName: 'Project 1',
			status: 'planning',
			phase: 'Research Design',
			summary: 'Understanding how people with IDD actually use AI tools',
			description: 'A mixed-methods research study examining the current state, usage, and effects of generative AI tools for people with intellectual disabilities.',
			recentActivity: 'Partnership discussions ongoing',
			people: ['Research Team', 'Ryan Broderick', 'Shea Tanis']
		},
		{
			id: 'project-2',
			name: 'IEP Navigator',
			shortName: 'Project 2',
			status: 'planning',
			phase: 'Vision',
			summary: 'Helping transition-age youth participate in their IEP process',
			description: 'An LLM-backed tool that translates complex IEP documents into accessible formats and helps users structure their input into compliant, actionable language.',
			recentActivity: 'Concept development',
			people: ['TBD']
		},
		{
			id: 'project-3',
			name: 'Ambient Assistive Tech',
			shortName: 'Project 3',
			status: 'pending',
			phase: 'Research',
			summary: 'Long-term vision for context-aware cognitive support',
			description: 'Design exploration for next-generation cognitive interfaces built into the environment—moving beyond screen-bound chatbots into ambient, context-aware infrastructure.',
			recentActivity: 'Vision articulation',
			people: ['TBD']
		}
	];

	function getStatusClass(status: string): string {
		switch (status) {
			case 'active': return 'status-active';
			case 'planning': return 'status-planning';
			case 'pending': return 'status-pending';
			default: return 'status-pending';
		}
	}

	function getStatusLabel(status: string): string {
		switch (status) {
			case 'active': return 'Active';
			case 'planning': return 'Planning';
			case 'pending': return 'Not yet started';
			default: return status;
		}
	}
</script>

<svelte:head>
	<title>Home - Aristoi Platform</title>
</svelte:head>

<div class="space-y-8">
	<!-- Welcome section -->
	<section class="text-center py-6">
		<h1 class="text-3xl font-bold text-gray-900 mb-3">
			Welcome to Aristoi
		</h1>
		<p class="text-lg text-gray-600 max-w-2xl mx-auto simple-only">
			This is where we work together on building tools for independence and dignity.
		</p>
		<p class="text-gray-600 max-w-2xl mx-auto detail-only">
			The Aristoi Institute's internal collaboration platform. Here you can see what we're working on,
			find your tasks, and contribute to our shared work. This platform is itself Project 0 —
			we're building it together.
		</p>
	</section>

	<!-- Quick actions -->
	<section aria-labelledby="quick-actions-heading" class="bg-primary-50 rounded-xl p-6">
		<h2 id="quick-actions-heading" class="sr-only">Quick actions</h2>
		<div class="flex flex-wrap gap-4 justify-center">
			<a href="/tasks" class="btn-primary">
				✓ See my tasks
			</a>
			<a href="/support" class="btn-secondary">
				🤝 Ask for help
			</a>
			<a href="/projects" class="btn-ghost">
				📋 All projects
			</a>
		</div>
	</section>

	<!-- Projects overview -->
	<section aria-labelledby="projects-heading">
		<div class="flex items-center justify-between mb-4">
			<h2 id="projects-heading" class="text-xl font-semibold text-gray-900">
				Our Projects
			</h2>
			<a href="/projects" class="text-sm text-primary-600 hover:text-primary-700">
				View all →
			</a>
		</div>

		<div class="grid gap-4 md:grid-cols-2">
			{#each projects as project}
				<article class="card">
					<div class="card-header flex items-start justify-between gap-4">
						<div>
							<h3 class="font-semibold text-gray-900">
								<span class="simple-only">{project.shortName}</span>
								<span class="detail-only">{project.name}</span>
							</h3>
							<p class="text-sm text-gray-500 mt-1 simple-only">
								{project.summary}
							</p>
						</div>
						<span class="status-badge {getStatusClass(project.status)}">
							{getStatusLabel(project.status)}
						</span>
					</div>
					<div class="card-body">
						<p class="text-gray-600 detail-only mb-3">
							{project.description}
						</p>
						<div class="flex items-center justify-between text-sm">
							<span class="text-gray-500">
								<span class="detail-only">Current phase: </span>
								<span class="font-medium text-gray-700">{project.phase}</span>
							</span>
							<a
								href="/projects/{project.id}"
								class="text-primary-600 hover:text-primary-700"
							>
								<span class="simple-only">Open</span>
								<span class="detail-only">View details</span> →
							</a>
						</div>
					</div>
				</article>
			{/each}
		</div>
	</section>

	<!-- Work in progress notice -->
	<section class="placeholder-charm">
		Building this platform together
	</section>
</div>
