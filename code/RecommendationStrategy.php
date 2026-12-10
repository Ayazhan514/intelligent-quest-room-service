<?php
declare(strict_types=1);

interface RecommendationStrategy
{
    /** @param array<int, array<string,mixed>> $quests */
    public function recommend(array $quests, array $preferences = []): array;
}

final class BudgetStrategy implements RecommendationStrategy
{
    public function recommend(array $quests, array $preferences = []): array
    {
        $limit = isset($preferences['max_price']) ? (float)$preferences['max_price'] : INF;
        $items = array_filter($quests, static fn(array $q): bool => isset($q['price']) && (float)$q['price'] <= $limit);
        usort($items, static fn(array $a,array $b): int => (float)$a['price'] <=> (float)$b['price']);
        return array_values($items);
    }
}

final class DifficultyStrategy implements RecommendationStrategy
{
    public function recommend(array $quests, array $preferences = []): array
    {
        $wanted = (string)($preferences['difficulty'] ?? 'medium');
        usort($quests, static function(array $a,array $b) use ($wanted): int {
            return ((($a['difficulty'] ?? '') === $wanted) ? 0 : 1)
                <=> ((($b['difficulty'] ?? '') === $wanted) ? 0 : 1);
        });
        return $quests;
    }
}

final class RecommendationService
{
    public function __construct(private RecommendationStrategy $strategy) {}
    public function changeStrategy(RecommendationStrategy $strategy): void { $this->strategy = $strategy; }
    public function getRecommendations(array $quests, array $preferences = []): array
    {
        return $this->strategy->recommend($quests, $preferences);
    }
}
