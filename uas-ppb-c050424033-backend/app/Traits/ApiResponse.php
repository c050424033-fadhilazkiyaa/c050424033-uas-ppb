<?php

namespace App\Traits;

use Illuminate\Http\JsonResponse;

trait ApiResponse
{
    /**
     * Response sukses.
     *
     * @param  mixed   $data
     * @param  string  $message
     * @param  int     $code
     * @return JsonResponse
     */
    protected function successResponse(mixed $data = null, string $message = 'Berhasil.', int $code = 200): JsonResponse
    {
        $response = [
            'success' => true,
            'message' => $message,
        ];

        if (!is_null($data)) {
            $response['data'] = $data;
        }

        return response()->json($response, $code);
    }

    /**
     * Response sukses dengan pagination.
     *
     * @param  mixed   $data
     * @param  mixed   $paginator
     * @param  string  $message
     * @return JsonResponse
     */
    protected function paginatedResponse(mixed $data, mixed $paginator, string $message = 'Data berhasil diambil.'): JsonResponse
    {
        return response()->json([
            'success' => true,
            'message' => $message,
            'data'    => $data,
            'meta'    => [
                'current_page' => $paginator->currentPage(),
                'last_page'    => $paginator->lastPage(),
                'per_page'     => $paginator->perPage(),
                'total'        => $paginator->total(),
            ],
        ]);
    }

    /**
     * Response error.
     *
     * @param  string  $message
     * @param  mixed   $errors
     * @param  int     $code
     * @return JsonResponse
     */
    protected function errorResponse(string $message = 'Terjadi kesalahan.', mixed $errors = null, int $code = 400): JsonResponse
    {
        $response = [
            'success' => false,
            'message' => $message,
        ];

        if (!is_null($errors)) {
            $response['errors'] = $errors;
        }

        return response()->json($response, $code);
    }
}
