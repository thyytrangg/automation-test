*** Settings ***
Documentation    Login functionality test cases
Library          SeleniumLibrary
Library          BuiltIn
Resource         ../resources/locators.resource
Resource         ../resources/variables.resource
Resource         ../resources/keywords.resource

Test Setup       Open Browser To Login Page
Test Teardown    Close Browser


*** Test Cases ***
TC_AUTH_09 - Đăng nhập thành công (User thường)
    [Tags]    auth    login    positive    critical
    Input Credentials    ${USER_EMAIL}    ${USER_PASS}
    Submit Login
    Verify Toast Or Alert Contains    Login successful
    Verify Login Success User

TC_AUTH_10 - Đăng nhập thất bại: Sai Email/Pass
    [Tags]    auth    login    negative    high
    Input Credentials    ${USER_EMAIL}    ${WRONG_PASS}
    Submit Login
    Verify Toast Or Alert Contains    Invalid Credentails
    Verify Stayed On Login Page

TC_AUTH_11 - Validate: Email sai định dạng
    [Tags]    auth    login    validation
    Input Credentials    ${INVALID_FORMAT_EMAIL}    anypass123
    Submit Login
    Verify Stayed On Login Page
    Verify Field Error Contains    email    Enter a valid email

TC_AUTH_12 - Không nhập email/pass
    [Tags]    auth    login    negative    high
    Input Credentials    ${EMPTY}    ${EMPTY}
    Submit Login
    Verify Stayed On Login Page
    Verify Field Error Contains    email       Email is required 
    Verify Field Error Contains    password    Password is required

TC_AUTH_13 - Đăng nhập quyền Admin
    [Tags]    auth    login    admin    critical
    Input Credentials    ${ADMIN_EMAIL}    ${ADMIN_PASS}
    Submit Login
    Verify Toast Or Alert Contains    Login successful
    Verify Login Success Admin