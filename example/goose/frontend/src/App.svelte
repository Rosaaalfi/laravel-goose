<script>
  import { onMount } from "svelte";

  let name = "";
  let health = "Checking API...";
  let greeting = "";
  let error = "";
  let loading = false;

  onMount(async () => {
    try {
      const response = await fetch("/api/health");
      if (!response.ok) throw new Error(`API returned ${response.status}`);
      health = await response.text();
    } catch (cause) {
      health = "unavailable";
      error = cause instanceof Error ? cause.message : "Could not reach the API.";
    }
  });

  async function submit(event) {
    event.preventDefault();
    error = "";
    greeting = "";
    loading = true;

    try {
      const response = await fetch(`/api/greeting/${encodeURIComponent(name.trim())}`);
      const body = await response.text();
      if (!response.ok) throw new Error(body || `API returned ${response.status}`);
      greeting = body;
    } catch (cause) {
      error = cause instanceof Error ? cause.message : "Could not reach the API.";
    } finally {
      loading = false;
    }
  }
</script>

<svelte:head>
  <title>Goose API with Svelte</title>
  <meta
    name="description"
    content="A Svelte frontend calling a Goose and Plod HTTP API."
  />
</svelte:head>

<main>
  <section class="card" aria-labelledby="page-title">
    <p class="eyebrow">Goose backend example</p>
    <h1 id="page-title">Svelte talks to Goose</h1>
    <p class="intro">
      A small Svelte interface using a Goose API built with Plod and goose-http.
    </p>

    <div class="health" aria-live="polite">
      <span class:online={health === "ready"} class="indicator"></span>
      API status: <strong>{health}</strong>
    </div>

    <form on:submit={submit}>
      <label for="name">Your name</label>
      <div class="form-row">
        <input
          id="name"
          bind:value={name}
          autocomplete="name"
          maxlength="80"
          required
          placeholder="Ada"
        />
        <button type="submit" disabled={loading}>
          {loading ? "Sending..." : "Get greeting"}
        </button>
      </div>
    </form>

    {#if greeting}
      <p class="result" aria-live="polite">{greeting}</p>
    {/if}
    {#if error}
      <p class="error" role="alert">{error}</p>
    {/if}
  </section>
</main>
