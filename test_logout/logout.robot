*** Settings ***
Documentation    Logout functionality test cases
Library          SeleniumLibrary
Library          BuiltIn
Resource         ../resources/locators.resource
Resource         ../resources/variables.resource
Resource         ../resources/keywords.resource

Test Setup       Open Browser To Login Page
Test Teardown    Close Browser


*** Test Cases ***
TC_AUTH_14 - Logout - Đăng xuất hệ thống
    [Tags]    auth    logout    medium
    Login As User
    Open Avatar Menu
    Click Logout
    Verify Redirected To Login
    Verify Token Deleted
