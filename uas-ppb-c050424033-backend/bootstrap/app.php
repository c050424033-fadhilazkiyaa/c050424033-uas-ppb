<?php

use Illuminate\Auth\AuthenticationException;
use Illuminate\Database\Eloquent\ModelNotFoundException;
use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;
use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web:      __DIR__.'/../routes/web.php',
        api:      __DIR__.'/../routes/api.php',
        commands: __DIR__.'/../routes/console.php',
        health:   '/up',
    )
    ->withMiddleware(function (Middleware $middleware): void {
        // TIDAK menggunakan statefulApi() karena ini mobile app (Bearer token)
        // statefulApi() menambah session/cookie/CSRF middleware yang berat
        // dan tidak diperlukan untuk API mobile

        // Alias middleware untuk role & permission (Spatie)
        $middleware->alias([
            'role'       => \Spatie\Permission\Middleware\RoleMiddleware::class,
            'permission' => \Spatie\Permission\Middleware\PermissionMiddleware::class,
            'role_or_permission' => \Spatie\Permission\Middleware\RoleOrPermissionMiddleware::class,
            'check.periode' => \App\Http\Middleware\CheckPeriodeFeedbackAktif::class,
        ]);
    })
    ->withExceptions(function (Exceptions $exceptions): void {
        // Semua request ke api/* dikembalikan sebagai JSON
        $exceptions->shouldRenderJsonWhen(
            fn (Request $request) => $request->is('api/*'),
        );

        // ── Render exception sebagai JSON standar ─────────────────────────
        $exceptions->render(function (Throwable $e, Request $request) {
            if (!$request->is('api/*')) {
                return null; // Biarkan Laravel handle non-API request
            }

            // Validasi gagal (422)
            if ($e instanceof ValidationException) {
                return response()->json([
                    'success' => false,
                    'message' => 'Validasi gagal.',
                    'errors'  => $e->errors(),
                ], 422);
            }

            // Data tidak ditemukan (404)
            if ($e instanceof ModelNotFoundException) {
                $model = class_basename($e->getModel());
                return response()->json([
                    'success' => false,
                    'message' => "Data {$model} tidak ditemukan.",
                ], 404);
            }

            // Route/endpoint tidak ditemukan (404)
            if ($e instanceof NotFoundHttpException) {
                return response()->json([
                    'success' => false,
                    'message' => 'Endpoint tidak ditemukan.',
                ], 404);
            }

            // Unauthorized / token expired (401)
            if ($e instanceof AuthenticationException) {
                return response()->json([
                    'success' => false,
                    'message' => 'Unauthorized. Silakan login terlebih dahulu.',
                ], 401);
            }

            // Spatie UnauthorizedException (403)
            if ($e instanceof \Spatie\Permission\Exceptions\UnauthorizedException) {
                return response()->json([
                    'success' => false,
                    'message' => 'Anda tidak memiliki hak akses untuk melakukan aksi ini.',
                ], 403);
            }

            // Server error (500) — hanya tampilkan pesan detail di mode debug
            $message = config('app.debug')
                ? $e->getMessage()
                : 'Terjadi kesalahan pada server.';

            return response()->json([
                'success' => false,
                'message' => $message,
            ], 500);
        });
    })->create();
