<script lang="ts">
	// Sample data - will come from database later
	const tasks = [
		{
			id: 'task-1',
			title: 'Review architecture decisions',
			project: 'Project 0',
			status: 'todo',
			dueConsideration: 'This week',
			description: 'Look at the technology stack proposal and share your thoughts'
		},
		{
			id: 'task-2',
			title: 'Test the complexity toggle',
			project: 'Project 0',
			status: 'todo',
			dueConsideration: null,
			description: 'Try switching between simple and detailed views - does it help?'
		}
	];

	const requests = [
		{
			id: 'req-1',
			from: 'Rob',
			title: 'Share your experience with AI tools',
			project: 'Project 1',
			description: 'We want to understand how you use AI tools like ChatGPT',
			canDecline: true
		}
	];

	const waiting = [
		{
			id: 'wait-1',
			for: 'Tech team',
			title: 'Database setup',
			project: 'Project 0',
			status: 'in-progress'
		}
	];

	// Task completion - local state for demo
	let completedTasks = $state<string[]>([]);

	function toggleTask(taskId: string) {
		if (completedTasks.includes(taskId)) {
			completedTasks = completedTasks.filter(id => id !== taskId);
		} else {
			completedTasks = [...completedTasks, taskId];
		}
	}

	function isCompleted(taskId: string): boolean {
		return completedTasks.includes(taskId);
	}
</script>

<svelte:head>
	<title>My Tasks - Aristoi Platform</title>
</svelte:head>

<div class="space-y-8">
	<!-- Page header -->
	<header>
		<h1 class="text-2xl font-bold text-gray-900">My Tasks</h1>
		<p class="text-gray-600 mt-1 simple-only">
			What you need to do
		</p>
		<p class="text-gray-600 mt-1 detail-only">
			Here's everything that's waiting for you. Take your time — there's no rush.
		</p>
	</header>

	<!-- Tasks to do -->
	<section aria-labelledby="tasks-heading">
		<h2 id="tasks-heading" class="text-lg font-semibold text-gray-900 mb-4">
			Things to do
			{#if tasks.filter(t => !isCompleted(t.id)).length === 0}
				<span class="text-green-600 font-normal"> — All done! 🎉</span>
			{/if}
		</h2>

		{#if tasks.length === 0}
			<div class="card card-body text-center text-gray-500 py-8">
				<p class="text-lg">Nothing to do right now</p>
				<p class="text-sm mt-1">When someone asks you to do something, it will show up here</p>
			</div>
		{:else}
			<ul class="space-y-3" role="list">
				{#each tasks as task}
					<li
						class="card card-body flex items-start gap-4 transition-opacity
						       {isCompleted(task.id) ? 'opacity-50' : ''}"
					>
						<button
							onclick={() => toggleTask(task.id)}
							class="mt-1 w-6 h-6 rounded border-2 flex items-center justify-center
							       {isCompleted(task.id)
							         ? 'bg-green-500 border-green-500 text-white'
							         : 'border-gray-300 hover:border-primary-500'}"
							aria-pressed={isCompleted(task.id)}
							aria-label="{isCompleted(task.id) ? 'Mark as not done' : 'Mark as done'}: {task.title}"
						>
							{#if isCompleted(task.id)}
								<span aria-hidden="true">✓</span>
							{/if}
						</button>
						<div class="flex-1 min-w-0">
							<h3 class="font-medium text-gray-900 {isCompleted(task.id) ? 'line-through' : ''}">
								{task.title}
							</h3>
							<p class="text-sm text-gray-600 mt-1 detail-only">
								{task.description}
							</p>
							<div class="flex items-center gap-3 mt-2 text-sm text-gray-500">
								<span>{task.project}</span>
								{#if task.dueConsideration}
									<span>• Think about: {task.dueConsideration}</span>
								{/if}
							</div>
						</div>
					</li>
				{/each}
			</ul>
		{/if}
	</section>

	<!-- Requests from others -->
	<section aria-labelledby="requests-heading">
		<h2 id="requests-heading" class="text-lg font-semibold text-gray-900 mb-4">
			Requests for you
		</h2>

		{#if requests.length === 0}
			<div class="card card-body text-center text-gray-500 py-6">
				<p>No requests right now</p>
			</div>
		{:else}
			<ul class="space-y-3" role="list">
				{#each requests as request}
					<li class="card card-body">
						<div class="flex items-start justify-between gap-4">
							<div>
								<p class="text-sm text-gray-500">
									<span class="font-medium text-gray-700">{request.from}</span> is asking:
								</p>
								<h3 class="font-medium text-gray-900 mt-1">{request.title}</h3>
								<p class="text-sm text-gray-600 mt-1 detail-only">
									{request.description}
								</p>
								<p class="text-sm text-gray-500 mt-2">{request.project}</p>
							</div>
							<div class="flex gap-2">
								<button class="btn-primary text-sm">
									Accept
								</button>
								{#if request.canDecline}
									<button class="btn-ghost text-sm">
										Not now
									</button>
								{/if}
							</div>
						</div>
					</li>
				{/each}
			</ul>
		{/if}
	</section>

	<!-- Waiting on others -->
	<section aria-labelledby="waiting-heading" class="detail-only">
		<h2 id="waiting-heading" class="text-lg font-semibold text-gray-900 mb-4">
			Waiting for others
		</h2>

		{#if waiting.length === 0}
			<div class="card card-body text-center text-gray-500 py-6">
				<p>Not waiting on anything</p>
			</div>
		{:else}
			<ul class="space-y-3" role="list">
				{#each waiting as item}
					<li class="card card-body flex items-center justify-between">
						<div>
							<h3 class="font-medium text-gray-900">{item.title}</h3>
							<p class="text-sm text-gray-500 mt-1">
								Waiting for {item.for} • {item.project}
							</p>
						</div>
						<span class="status-badge status-planning">
							In progress
						</span>
					</li>
				{/each}
			</ul>
		{/if}
	</section>

	<!-- Help section -->
	<section class="bg-primary-50 rounded-xl p-6 text-center">
		<h2 class="font-semibold text-gray-900 mb-2">Need help with a task?</h2>
		<p class="text-gray-600 mb-4 simple-only">
			It's okay to ask for help.
		</p>
		<p class="text-gray-600 mb-4 detail-only">
			If something is confusing or you need support, you can ask for help any time.
			Someone from the team will get back to you.
		</p>
		<a href="/support" class="btn-primary">
			🤝 Ask for help
		</a>
	</section>
</div>
