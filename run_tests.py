#!/usr/bin/env python3
"""
Comprehensive Test Runner for Bitcoin Game Launcher
Runs all test suites: Launcher, Payment System, Game Modules, Asset Management
"""

import sys
import os
import time
from pathlib import Path

# Add project root to path
project_root = Path(__file__).parent
sys.path.insert(0, str(project_root))

def run_test_suite(test_file, suite_name):
    """Run a specific test suite"""
    print(f"\n🧪 Running {suite_name} Test Suite...")
    print("=" * 60)
    
    try:
        # Import and run the test suite
        module_name = test_file.replace('.py', '').replace('/', '.').replace('\\', '.')
        module = __import__(module_name, fromlist=['run_all_tests'])
        
        if hasattr(module, 'run_all_tests'):
            module.run_all_tests()
        elif hasattr(module, 'run_payment_tests'):
            module.run_payment_tests()
        elif hasattr(module, 'run_asset_tests'):
            module.run_asset_tests()
        else:
            print(f"❌ No test runner found in {test_file}")
            return False
            
        print(f"✅ {suite_name} tests completed successfully!")
        return True
        
    except Exception as e:
        print(f"❌ Error running {suite_name} tests: {e}")
        return False

def run_pytest_tests():
    """Run tests using pytest"""
    print("\n🔬 Running pytest test discovery...")
    print("=" * 60)
    
    try:
        import pytest
        import subprocess
        
        # Run pytest with verbose output
        result = subprocess.run([
            sys.executable, "-m", "pytest", 
            "tests/", 
            "-v", 
            "--tb=short",
            "--color=yes"
        ], capture_output=True, text=True)
        
        print(result.stdout)
        if result.stderr:
            print("STDERR:", result.stderr)
            
        return result.returncode == 0
        
    except Exception as e:
        print(f"❌ Error running pytest: {e}")
        return False

def main():
    """Main test runner"""
    print("🚀 Bitcoin Game Launcher - Comprehensive Test Suite")
    print("=" * 60)
    print(f"📁 Project Root: {project_root}")
    print(f"🐍 Python Version: {sys.version}")
    print("=" * 60)
    
    start_time = time.time()
    test_results = []
    
    # Test suites to run
    test_suites = [
        ("tests/test_launcher.py", "Launcher Integration"),
        ("tests/test_payment_system.py", "Lightning Payment System"),
        ("tests/test_asset_management.py", "Asset Management"),
    ]
    
    # Run individual test suites
    for test_file, suite_name in test_suites:
        if os.path.exists(test_file):
            success = run_test_suite(test_file, suite_name)
            test_results.append((suite_name, success))
        else:
            print(f"⚠️  Test file not found: {test_file}")
            test_results.append((suite_name, False))
    
    # Run pytest for comprehensive testing
    pytest_success = run_pytest_tests()
    test_results.append(("Pytest Discovery", pytest_success))
    
    # Summary
    end_time = time.time()
    duration = end_time - start_time
    
    print("\n" + "=" * 60)
    print("📊 TEST SUMMARY")
    print("=" * 60)
    
    passed = 0
    total = len(test_results)
    
    for suite_name, success in test_results:
        status = "✅ PASS" if success else "❌ FAIL"
        print(f"{status} {suite_name}")
        if success:
            passed += 1
    
    print(f"\n📈 Results: {passed}/{total} test suites passed")
    print(f"⏱️  Total Duration: {duration:.2f} seconds")
    
    if passed == total:
        print("🎉 All tests passed! The system is ready for production.")
        return 0
    else:
        print("⚠️  Some tests failed. Please review the output above.")
        return 1

if __name__ == "__main__":
    exit_code = main()
    sys.exit(exit_code) 