import unittest

from enable_android_desugaring import DESUGAR_COORDINATE, transform_gradle


class AndroidDesugaringTests(unittest.TestCase):
    def test_kotlin_dsl_enables_flag_and_dependency(self):
        source = """plugins {
    id("com.android.application")
}

android {
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
}

dependencies {
    implementation("org.example:sample:1.0")
}
"""
        result = transform_gradle(source, kotlin_dsl=True)
        self.assertIn("isCoreLibraryDesugaringEnabled = true", result)
        self.assertIn(f'coreLibraryDesugaring("{DESUGAR_COORDINATE}")', result)

    def test_groovy_enables_flag_and_dependency(self):
        source = """plugins {
    id 'com.android.application'
}

android {
    compileOptions {
        sourceCompatibility JavaVersion.VERSION_17
        targetCompatibility JavaVersion.VERSION_17
    }
}
"""
        result = transform_gradle(source, kotlin_dsl=False)
        self.assertIn("coreLibraryDesugaringEnabled true", result)
        self.assertIn(f"coreLibraryDesugaring '{DESUGAR_COORDINATE}'", result)

    def test_transform_is_idempotent(self):
        source = """android {
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
}
"""
        once = transform_gradle(source, kotlin_dsl=True)
        twice = transform_gradle(once, kotlin_dsl=True)
        self.assertEqual(once, twice)
        self.assertEqual(once.count(DESUGAR_COORDINATE), 1)

    def test_missing_compile_options_fails_closed(self):
        with self.assertRaisesRegex(ValueError, "compileOptions"):
            transform_gradle("android { }", kotlin_dsl=True)


if __name__ == "__main__":
    unittest.main()
