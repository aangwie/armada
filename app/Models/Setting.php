<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Setting extends Model
{
    protected $primaryKey = 'key';

    public $incrementing = false;

    protected $keyType = 'string';

    protected $fillable = [
        'key',
        'value',
    ];

    public static function valueOf(string $key, ?string $default = null): ?string
    {
        try {
            $value = static::query()->whereKey($key)->value('value');
        } catch (\Throwable) {
            return $default;
        }

        return is_string($value) ? $value : $default;
    }

    public static function putValue(string $key, ?string $value): void
    {
        static::query()->updateOrCreate(['key' => $key], ['value' => $value]);
    }

    public static function favicon(): ?string
    {
        $value = static::valueOf('favicon');

        return is_string($value) && str_starts_with($value, 'data:image/') ? $value : null;
    }
}
