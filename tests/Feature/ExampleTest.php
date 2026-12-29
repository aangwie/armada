<?php

namespace Tests\Feature;

// use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class ExampleTest extends TestCase
{
    /**
     * A basic test example.
     */
    public function test_the_application_returns_a_successful_response(): void
    {
        $response = $this->get('/');

        $response->assertRedirect('/login');
        $this->get('/login')->assertOk()->assertSee('Kode pada gambar');
        $this->getJson('/api/kendaraan')->assertStatus(426);
        $this->withHeaders([
            'X-App-Version' => '26.12.3',
            'X-App-Version-Code' => '261203',
        ])->getJson('/api/kendaraan')->assertUnauthorized();
    }
}
