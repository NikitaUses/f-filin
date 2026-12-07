import java.util.*;

public class Main {

    static Scanner scanner = new Scanner(System.in);
    static Random random = new Random(1);


    // Создание коллекции с выбором способа заполнения
    static List<Integer> createCollection(String name) {

        List<Integer> collection = new ArrayList<>();

        System.out.println("\nСоздание коллекции " + name);
        System.out.println("1. Псевдослучайное заполнение");
        System.out.println("2. Ручное заполнение");
        System.out.print("Выберите способ: ");

        int choice = scanner.nextInt();

        System.out.print("Введите размер коллекции: ");
        int size = scanner.nextInt();

        if (size < 0) {
            System.out.println("Размер не может быть отрицательным.");
            return collection;
        }

        // Псевдослучайное заполнение числами от 0 до 10
        if (choice == 1) {

            for (int i = 0; i < size; i++) {
                collection.add(random.nextInt(11));
            }

        // Ручное заполнение
        } else if (choice == 2) {

            System.out.println("Введите " + size + " элементов:");

            for (int i = 0; i < size; i++) {
                collection.add(scanner.nextInt());
            }

        } else {
            System.out.println("Неверный способ заполнения.");
        }

        return collection;
    }


    // Реализация 1: использование ArrayList
    static List<Integer> removeArrayList(
            List<Integer> a, List<Integer> b) {

        List<Integer> result = new ArrayList<>();

        // Перебираем элементы коллекции A
        for (Integer element : a) {

            // Проверяем наличие элемента в B
            if (!b.contains(element)) {
                result.add(element);
            }
        }

        return result;
    }


    // Реализация 2: использование Stack
    static List<Integer> removeStack(
            List<Integer> a, List<Integer> b) {

        Stack<Integer> stack = new Stack<>();

        // Помещаем все элементы A в стек
        for (Integer element : a) {
            stack.push(element);
        }

        List<Integer> result = new ArrayList<>();

        // Извлекаем элементы из стека
        while (!stack.empty()) {

            Integer element = stack.pop();

            // Если элемента нет в B, добавляем его в результат
            if (!b.contains(element)) {
                result.add(element);
            }
        }

        return result;
    }


    // Проведение эксперимента для разных размеров коллекций
    static void experiment() {

        int[] sizes = {100, 250, 500, 1000, 1500, 2000};

        String[] structs = {"ArrayList", "Stack"};

        int R = 20;

        System.out.println("\n================ ЭКСПЕРИМЕНТ ================\n");

        System.out.printf(
                "%-10s %-15s %-22s %-20s%n",
                "Размер N", "Структура", "Среднее время (мс)", "Размер результата"
        );

        System.out.println(
                "--------------------------------------------------------------------------"
        );

        for (int n : sizes) {

            List<Integer> dataA = new ArrayList<>();
            List<Integer> dataB = new ArrayList<>();

            int range = Math.max(10, n / 2);

            // Создаём исходную коллекцию A
            for (int i = 0; i < n; i++) {
                dataA.add(random.nextInt(range));
            }

            // Создаём исходную коллекцию B
            for (int i = 0; i < n; i++) {
                dataB.add(random.nextInt(range));
            }

            // Перебираем две реализации алгоритма
            for (int s = 0; s < 2; s++) {

                long sum = 0;
                List<Integer> result = new ArrayList<>();

                // Выполняем прогревочный запуск и повторения
                for (int r = -1; r < R; r++) {

                    // Создаём копии исходных коллекций
                    List<Integer> a = new ArrayList<>(dataA);
                    List<Integer> b = new ArrayList<>(dataB);

                    long start = System.nanoTime();

                    // Выбираем реализацию алгоритма
                    if (s == 0) {
                        result = removeArrayList(a, b);
                    } else {
                        result = removeStack(a, b);
                    }

                    long time = System.nanoTime() - start;

                    // Не учитываем прогревочный запуск
                    if (r >= 0) {
                        sum += time;
                    }
                }

                // Выводим результаты эксперимента
                System.out.printf(
                        "%-10d %-15s %-22.3f %-20d%n",
                        n,
                        structs[s],
                        sum / (double) R / 1e6,
                        result.size()
                );
            }

            System.out.println(
                    "--------------------------------------------------------------------------"
            );
        }

        System.out.println("\nЭксперимент завершён.");
    }


    public static void main(String[] args) {

        // Создаём коллекции A и B
        List<Integer> a = createCollection("A");
        List<Integer> b = createCollection("B");

        System.out.println("\nИсходная коллекция A: " + a);
        System.out.println("Исходная коллекция B: " + b);

        // Выполняем алгоритм с ArrayList
        List<Integer> resultArrayList = removeArrayList(a, b);

        // Выполняем алгоритм со Stack
        List<Integer> resultStack = removeStack(a, b);

        System.out.println("\nРезультат ArrayList: " + resultArrayList);
        System.out.println("Результат Stack: " + resultStack);

        // Запускаем эксперимент
        experiment();
    }
}
