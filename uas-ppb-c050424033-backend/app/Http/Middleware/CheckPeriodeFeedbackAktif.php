<?php

namespace App\Http\Middleware;

use App\Models\PeriodeFeedback;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class CheckPeriodeFeedbackAktif
{
    public function handle(Request $request, Closure $next): Response
    {
        $periode = PeriodeFeedback::aktif()->first();

        if (!$periode) {
            return response()->json([
                'message' => 'Tidak ada periode feedback yang aktif saat ini.',
            ], 403);
        }

        // Inject periode ke dalam request agar bisa dipakai di controller
        $request->merge(['periode_aktif' => $periode]);

        return $next($request);
    }
}
