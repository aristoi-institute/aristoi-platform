<script lang="ts">
	let requestType = $state<'help' | 'feedback' | 'idea' | null>(null);
	let submitted = $state(false);

	function selectType(type: 'help' | 'feedback' | 'idea') {
		requestType = type;
	}

	function handleSubmit(event: Event) {
		event.preventDefault();
		// In real app: submit to API
		submitted = true;
	}

	function reset() {
		requestType = null;
		submitted = false;
	}
</script>

<svelte:head>
	<title>Get Help - Aristoi Platform</title>
</svelte:head>

<div class="max-w-2xl mx-auto space-y-8">
	<!-- Page header -->
	<header class="text-center">
		<h1 class="text-2xl font-bold text-gray-900">Get Help</h1>
		<p class="text-gray-600 mt-2 simple-only">
			It's okay to ask for help. We're here for you.
		</p>
		<p class="text-gray-600 mt-2 detail-only">
			Whether you're stuck on something, have feedback, or just want to share an idea,
			this is the place. Someone from the team will get back to you.
		</p>
	</header>

	{#if submitted}
		<!-- Success state -->
		<div class="card card-body text-center py-12">
			<div class="text-5xl mb-4">✅</div>
			<h2 class="text-xl font-semibold text-gray-900 mb-2">Got it!</h2>
			<p class="text-gray-600 mb-6 simple-only">
				Someone will get back to you soon.
			</p>
			<p class="text-gray-600 mb-6 detail-only">
				Your request has been submitted. A member of the team will reach out to you,
				usually within a day or two. Thank you for reaching out.
			</p>
			<button onclick={reset} class="btn-primary">
				Send another message
			</button>
		</div>
	{:else if requestType === null}
		<!-- Type selection -->
		<section aria-labelledby="type-heading">
			<h2 id="type-heading" class="text-lg font-semibold text-gray-900 mb-4 text-center">
				What can we help with?
			</h2>

			<div class="grid gap-4 sm:grid-cols-3">
				<button
					onclick={() => selectType('help')}
					class="card card-body text-center hover:border-primary-300 focus:border-primary-500
					       focus:outline-none focus:ring-2 focus:ring-primary-500 focus:ring-offset-2"
				>
					<div class="text-4xl mb-3">🤝</div>
					<h3 class="font-semibold text-gray-900">I need help</h3>
					<p class="text-sm text-gray-600 mt-1 detail-only">
						Stuck on something or confused
					</p>
				</button>

				<button
					onclick={() => selectType('feedback')}
					class="card card-body text-center hover:border-primary-300 focus:border-primary-500
					       focus:outline-none focus:ring-2 focus:ring-primary-500 focus:ring-offset-2"
				>
					<div class="text-4xl mb-3">💬</div>
					<h3 class="font-semibold text-gray-900">I have feedback</h3>
					<p class="text-sm text-gray-600 mt-1 detail-only">
						Something worked well or didn't
					</p>
				</button>

				<button
					onclick={() => selectType('idea')}
					class="card card-body text-center hover:border-primary-300 focus:border-primary-500
					       focus:outline-none focus:ring-2 focus:ring-primary-500 focus:ring-offset-2"
				>
					<div class="text-4xl mb-3">💡</div>
					<h3 class="font-semibold text-gray-900">I have an idea</h3>
					<p class="text-sm text-gray-600 mt-1 detail-only">
						A suggestion or new thought
					</p>
				</button>
			</div>
		</section>
	{:else}
		<!-- Request form -->
		<div class="card">
			<div class="card-header flex items-center justify-between">
				<h2 class="font-semibold text-gray-900">
					{#if requestType === 'help'}
						Ask for help
					{:else if requestType === 'feedback'}
						Share feedback
					{:else}
						Share an idea
					{/if}
				</h2>
				<button onclick={() => requestType = null} class="btn-ghost text-sm">
					← Back
				</button>
			</div>
			<form onsubmit={handleSubmit} class="card-body space-y-4">
				<div>
					<label for="message" class="block text-sm font-medium text-gray-700 mb-2">
						{#if requestType === 'help'}
							What do you need help with?
						{:else if requestType === 'feedback'}
							What would you like to share?
						{:else}
							What's your idea?
						{/if}
					</label>
					<textarea
						id="message"
						name="message"
						rows="4"
						class="input"
						placeholder="{requestType === 'help'
							? 'Describe what you need help with...'
							: requestType === 'feedback'
							? 'Share your feedback...'
							: 'Describe your idea...'}"
						required
					></textarea>
				</div>

				<div class="detail-only">
					<label for="context" class="block text-sm font-medium text-gray-700 mb-2">
						Related to (optional)
					</label>
					<select id="context" name="context" class="input">
						<option value="">Not specific to a project</option>
						<option value="project-0">Project 0: Inclusive Governance</option>
						<option value="project-1">Project 1: IDD & AI Study</option>
						<option value="project-2">Project 2: IEP Navigator</option>
						<option value="project-3">Project 3: Ambient Tech</option>
						<option value="platform">This platform itself</option>
					</select>
				</div>

				<div class="detail-only">
					<label for="urgency" class="block text-sm font-medium text-gray-700 mb-2">
						How urgent is this?
					</label>
					<div class="flex gap-4">
						<label class="flex items-center gap-2">
							<input type="radio" name="urgency" value="not-urgent" class="text-primary-600" checked />
							<span class="text-sm text-gray-700">Not urgent</span>
						</label>
						<label class="flex items-center gap-2">
							<input type="radio" name="urgency" value="somewhat" class="text-primary-600" />
							<span class="text-sm text-gray-700">Somewhat</span>
						</label>
						<label class="flex items-center gap-2">
							<input type="radio" name="urgency" value="urgent" class="text-primary-600" />
							<span class="text-sm text-gray-700">Urgent</span>
						</label>
					</div>
				</div>

				<div class="pt-4 flex gap-3">
					<button type="submit" class="btn-primary">
						Send
					</button>
					<button type="button" onclick={() => requestType = null} class="btn-ghost">
						Cancel
					</button>
				</div>
			</form>
		</div>
	{/if}

	<!-- Reassurance -->
	<section class="text-center text-gray-500 text-sm">
		<p>
			<span class="simple-only">Asking for help is always okay.</span>
			<span class="detail-only">
				We're building this together. Every question helps us understand how to make things better.
				There's no such thing as a "dumb question" here.
			</span>
		</p>
	</section>
</div>
