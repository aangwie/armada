<!doctype html>
<html lang="id">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>@yield('title') · Armada</title>
    @vite(['resources/css/app.css', 'resources/js/app.js'])
</head>
<body class="min-h-screen bg-linear-to-br from-teal-100 via-sky-50 to-indigo-200 bg-fixed text-slate-900 antialiased">
    <header class="border-b border-white/60 bg-white/35 backdrop-blur-xl">
        <nav class="mx-auto flex max-w-7xl items-center justify-between px-5 py-5">
            <a class="text-3xl font-black tracking-tight" href="/">Armada<span class="text-teal-700">.</span></a>
            @auth
            <div class="actions"><a href="/">Inventaris kendaraan</a><form method="post" action="{{ route('logout') }}">@csrf<button class="cursor-pointer">Keluar</button></form></div>
            @endauth
        </nav>
    </header>
    <main class="mx-auto max-w-7xl px-5 py-10">
        @if(session('status'))<p role="status" class="mb-6 rounded-xl bg-emerald-100 p-4 text-emerald-950">{{ session('status') }}</p>@endif
        @yield('content')
    </main>
</body>
</html>
