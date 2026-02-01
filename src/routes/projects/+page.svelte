<script lang="ts">
	// Sample data - will come from database later
	// Same data as home page for now - will be refactored to shared store/API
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
	<title>Projects - Aristoi Platform</title>
</svelte:head>

<div class="space-y-8">
	<!-- Page header -->
	<header>
		<h1 class="text-2xl font-bold text-gray-900">Projects</h1>
		<p class="text-gray-600 mt-1 simple-only">
			What we're working on
		</p>
		<p class="text-gray-600 mt-1 detail-only">
			The Aristoi Institute's current projects. Each one is designed to build tools and
			knowledge that help people with intellectual disabilities live with more independence and dignity.
		</p>
	</header>

	<!-- Projects list -->
	<section>
		<ul class="space-y-4" role="list">
			{#each projects as project}
				<li>
					<article class="card">
						<div class="card-header">
							<div class="flex items-start justify-between gap-4">
								<div>
									<h2 class="text-lg font-semibold text-gray-900">
										<span class="simple-only">{project.shortName}: </span>
										{project.name}
									</h2>
									<p class="text-gray-600 mt-1">
										{project.summary}
									</p>
								</div>
								<span class="status-badge {getStatusClass(project.status)} flex-shrink-0">
									{getStatusLabel(project.status)}
								</span>
							</div>
						</div>
						<div class="card-body space-y-4">
							<p class="text-gray-600 detail-only">
								{project.description}
							</p>

							<div class="grid grid-cols-2 gap-4 text-sm">
								<div>
									<span class="text-gray-500">Current phase</span>
									<p class="font-medium text-gray-900">{project.phase}</p>
								</div>
								<div>
									<span class="text-gray-500">Recent activity</span>
									<p class="font-medium text-gray-900">{project.recentActivity}</p>
								</div>
							</div>

							<div class="detail-only">
								<span class="text-sm text-gray-500">People involved</span>
								<p class="text-sm font-medium text-gray-900">
									{project.people.join(', ')}
								</p>
							</div>

							<div class="flex gap-3 pt-2">
								<a href="/projects/{project.id}" class="btn-primary text-sm">
									<span class="simple-only">Open</span>
									<span class="detail-only">View project</span>
								</a>
								<button class="btn-ghost text-sm">
									Share update
								</button>
							</div>
						</div>
					</article>
				</li>
			{/each}
		</ul>
	</section>

	<!-- Have an idea? -->
	<section class="bg-accent-50 rounded-xl p-6 text-center">
		<h2 class="font-semibold text-gray-900 mb-2">Have an idea?</h2>
		<p class="text-gray-600 mb-4">
			<span class="simple-only">Share your thoughts with us.</span>
			<span class="detail-only">
				If you have an idea for a project or a way to improve something we're working on,
				we want to hear it.
			</span>
		</p>
		<button class="btn-primary">
			💡 Share an idea
		</button>
	</section>
</div>
