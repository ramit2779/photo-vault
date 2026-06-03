#pragma once
// Minimal atlstr.h stub — implements CA2W and CW2A using Win32 MultiByteToWideChar /
// WideCharToMultiByte so the build works when ATL is not installed.
// Only the subset used by flutter_secure_storage_windows is provided.
#ifndef _ATLSTR_COMPAT_H_
#define _ATLSTR_COMPAT_H_

#include <windows.h>
#include <string>

// CA2W: converts narrow (ANSI/UTF-8) string to a wide string.
// Real ATL CA2W exposes a public m_psz member (LPWSTR); we replicate that.
class CA2W {
  std::wstring _w;
public:
  LPWSTR m_psz;

  explicit CA2W(const char* s, UINT cp = CP_ACP) : m_psz(nullptr) {
    if (!s) return;
    int n = ::MultiByteToWideChar(cp, 0, s, -1, nullptr, 0);
    if (n > 0) {
      _w.resize(static_cast<size_t>(n));
      ::MultiByteToWideChar(cp, 0, s, -1, _w.data(), n);
      _w.resize(::wcslen(_w.c_str()));
      m_psz = _w.data();
    }
  }

  // Non-copyable — m_psz would dangle after a copy of _w
  CA2W(const CA2W&) = delete;
  CA2W& operator=(const CA2W&) = delete;

  operator LPCWSTR() const noexcept { return _w.c_str(); }
  operator LPWSTR()  noexcept { return m_psz; }
};

// CW2A: converts wide string to narrow (ANSI/UTF-8) string.
class CW2A {
  std::string _a;
public:
  explicit CW2A(const wchar_t* s, UINT cp = CP_ACP) {
    if (!s) return;
    int n = ::WideCharToMultiByte(cp, 0, s, -1, nullptr, 0, nullptr, nullptr);
    if (n > 0) {
      _a.resize(static_cast<size_t>(n));
      ::WideCharToMultiByte(cp, 0, s, -1, _a.data(), n, nullptr, nullptr);
      _a.resize(::strlen(_a.c_str()));
    }
  }

  operator LPCSTR()      const noexcept { return _a.c_str(); }
  operator std::string() const { return _a; }
};

#endif // _ATLSTR_COMPAT_H_
