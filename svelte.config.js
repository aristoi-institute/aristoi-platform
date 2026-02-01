import adapter from '@sveltejs/adapter-node';

/** @type {import('@sveltejs/kit').Config} */
const config = {
	kit: {
		adapter: adapter({
			// Build output directory
			out: 'build'
		}),
		// Alias for imports
		alias: {
			$components: 'src/lib/components',
			$db: 'src/lib/db'
		}
	}
};

export default config;
