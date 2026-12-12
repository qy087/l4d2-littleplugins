#define GAMEDATA_HEADER		"//2"

void vCheckGameDataFile()
{
	char sPath[PLATFORM_MAX_PATH], sLine[16];
	BuildPath(Path_SM, sPath, sizeof(sPath), "gamedata/%s.txt", PLUGIN_NAME);

	File hFile = OpenFile(sPath, "r", false);
	if (hFile != null)
	{
		bool bUpToDate = hFile.ReadLine(sLine, sizeof(sLine)) && StrEqual(sLine, GAMEDATA_HEADER);
		delete hFile;

		if (bUpToDate)
			return;
	}

	hFile = OpenFile(sPath, "w", false);
	if (hFile == null)
	{
		LogError("[surfaceprops] cannot write \"%s\"", sPath);
		return;
	}

	hFile.WriteLine(GAMEDATA_HEADER);
	hFile.WriteLine("\"Games\"");
	hFile.WriteLine("{");
	hFile.WriteLine("	\"left4dead2\"");
	hFile.WriteLine("	{");
	hFile.WriteLine("		\"Addresses\"");
	hFile.WriteLine("		{");
	hFile.WriteLine("			\"g_BSPData\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"library\"		\"engine\"");
	hFile.WriteLine("				\"linux\"");
	hFile.WriteLine("				{");
	hFile.WriteLine("					\"signature\"		\"g_BSPData\"");
	hFile.WriteLine("				}");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"physprops\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"library\"		\"engine\"");
	hFile.WriteLine("				\"linux\"");
	hFile.WriteLine("				{");
	hFile.WriteLine("					\"signature\"		\"physprops\"");
	hFile.WriteLine("				}");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"g_pDispCollTrees\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"library\"		\"engine\"");
	hFile.WriteLine("				\"linux\"");
	hFile.WriteLine("				{");
	hFile.WriteLine("					\"signature\"		\"g_pDispCollTrees\"");
	hFile.WriteLine("				}");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"g_DispCollTreeCount\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"library\"		\"engine\"");
	hFile.WriteLine("				\"linux\"");
	hFile.WriteLine("				{");
	hFile.WriteLine("					\"signature\"		\"g_DispCollTreeCount\"");
	hFile.WriteLine("				}");
	hFile.WriteLine("			}");
	hFile.WriteLine("		}");
	hFile.WriteLine("");
	hFile.WriteLine("		\"Signatures\"");
	hFile.WriteLine("		{");
	hFile.WriteLine("			\"g_BSPData\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"library\"		\"engine\"");
	hFile.WriteLine("				\"linux\"			\"@g_BSPData\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"physprops\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"library\"		\"engine\"");
	hFile.WriteLine("				\"linux\"			\"@physprops\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"g_pDispCollTrees\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"library\"		\"engine\"");
	hFile.WriteLine("				\"linux\"			\"@g_pDispCollTrees\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"g_DispCollTreeCount\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"library\"		\"engine\"");
	hFile.WriteLine("				\"linux\"			\"@g_DispCollTreeCount\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("		}");
	hFile.WriteLine("");
	hFile.WriteLine("		\"Offsets\"");
	hFile.WriteLine("		{");
	hFile.WriteLine("			\"CCollisionBSPData::numtextures\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"580\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"CCollisionBSPData::map_surfaces\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"588\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"CSurface_t::surfaceProps\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"4\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"CSurface_t::size\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"8\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"CDispCollTree::surfaceProps\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"108\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"CDispCollTree::size\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"244\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"IPhysicsSurfaceProps::GetSurfaceIndex\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"4\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"BSP::lump_count\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"64\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"BSP::lump_entry_size\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"16\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"BSP::lump_entry_size_alt\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"16\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"BSP::lump_entry_size_old\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"8\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"BSP::lump_texinfo\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"6\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"BSP::lump_faces\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"7\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"BSP::lump_faces_hdr\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"58\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"BSP::face_size\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"56\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"BSP::face_offset_texinfo\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"10\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"BSP::face_offset_dispinfo\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"12\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"BSP::texinfo_size\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"72\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("			\"BSP::texinfo_offset_texdata\"");
	hFile.WriteLine("			{");
	hFile.WriteLine("				\"linux\"	\"68\"");
	hFile.WriteLine("			}");
	hFile.WriteLine("		}");
	hFile.WriteLine("	}");
	hFile.WriteLine("}");

	FlushFile(hFile);
	delete hFile;
}
