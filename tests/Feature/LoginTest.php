<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Tests\TestCase;

class LoginTest extends TestCase
{
    use RefreshDatabase;

    public function test_web_login_with_email_and_logout(): void
    {
        $user = User::factory()->create();
        $id = $this->get('/login')->viewData('captcha_id');
        $this->post('/login', [
            'identifier' => $user->email, 'password' => 'password',
            'captcha_id' => $id, 'captcha' => Cache::get('captcha:'.$id),
        ])->assertRedirect('/');
        $this->assertAuthenticatedAs($user);
        $this->post('/logout')->assertRedirect('/login');
        $this->assertGuest();
    }

    public function test_phone_login_requires_fresh_captcha_and_issues_revocable_token(): void
    {
        User::factory()->create(['phone' => '628123456789']);
        $this->withHeaders([
            'X-App-Version' => '26.12.3',
            'X-App-Version-Code' => '261203',
            'X-App-Platform' => 'android',
        ]);
        $id = $this->getJson('/api/captcha')->json('captcha_id');
        $payload = ['identifier' => '08123456789', 'password' => 'password', 'captcha_id' => $id, 'captcha' => Cache::get('captcha:'.$id)];
        $this->postJson('/api/login', array_merge($payload, ['captcha' => 'WRONG']))->assertUnprocessable();
        $this->postJson('/api/login', $payload)->assertUnprocessable();
        $id = $this->getJson('/api/captcha')->json('captcha_id');
        $payload['captcha_id'] = $id;
        $payload['captcha'] = Cache::get('captcha:'.$id);
        $token = $this->postJson('/api/login', $payload)->assertOk()->json('access_token');
        auth()->forgetGuards();
        $this->withToken($token)->getJson('/api/kendaraan')->assertOk();
        $this->postJson('/api/logout')->assertNoContent();
        auth()->forgetGuards();
        $this->getJson('/api/kendaraan')->assertUnauthorized();
    }
}
